import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/rate_repository.dart';
import '../models/currency.dart';
import '../view_models/converter_view_model.dart';
import '../widgets/currency_row.dart';
import '../widgets/primary_button.dart';
import '../widgets/rate_status_line.dart';
import 'add_currency_screen.dart';
import 'history_screen.dart';

/// The main page: every currency, with amounts that can be edited.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({
    required this.viewModel,
    required this.rates,
    super.key,
  });

  final ConverterViewModel viewModel;
  final RateRepository rates;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  /// The row showing Pin and Delete, if any.
  String? _openCode;

  ConverterViewModel get _viewModel => widget.viewModel;

  void _setOpen(String? code) => setState(() => _openCode = code);

  void _openPage(Widget page) {
    FocusManager.instance.primaryFocus?.unfocus();
    _setOpen(null);
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => page),
      ),
    );
  }

  void _openHistory(String code) {
    _openPage(
      HistoryScreen(
        rates: widget.rates,
        table: _viewModel.table!,
        from: code,
        to: _viewModel.partnerFor(code),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildList()),
            // The keyboard needs the room while the person is typing.
            if (!isTyping) _buildBottom(),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    final codes = _viewModel.codes;
    return ListView.builder(
      padding: const EdgeInsets.all(AppShape.gutter),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: codes.length,
      itemBuilder: (context, index) {
        final code = codes[index];
        return CurrencyRow(
          key: ValueKey(code),
          currency: currencyOf(code),
          amount: _viewModel.amountText(code),
          isActive: code == _viewModel.activeCode,
          isPinned: _viewModel.isPinned(code),
          isOpen: code == _openCode,
          canDelete: _viewModel.canRemove,
          onActivate: () {
            if (_openCode != null) _setOpen(null);
            _viewModel.activate(code);
          },
          onChanged: _viewModel.type,
          onOpenChanged: (isOpen) {
            if (isOpen) {
              _setOpen(code);
            } else if (_openCode == code) {
              _setOpen(null);
            }
          },
          onHistory: () => _openHistory(code),
          onPin: () {
            _setOpen(null);
            _viewModel.togglePin(code);
          },
          onDelete: () {
            _setOpen(null);
            _viewModel.remove(code);
          },
        );
      },
    );
  }

  Widget _buildBottom() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RateStatusLine(
            table: _viewModel.table!,
            isOffline: _viewModel.isOffline,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => _openHistory(_viewModel.activeCode),
                icon: const Icon(
                  Icons.trending_up,
                  color: AppColors.brandOrange,
                ),
                label: const Text('History'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 64),
                  foregroundColor: AppColors.ink,
                  textStyle: AppText.button.copyWith(fontFamily: 'Baloo 2'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: 'Add currency',
                  icon: Icons.add,
                  onPressed: () =>
                      _openPage(AddCurrencyScreen(viewModel: _viewModel)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
