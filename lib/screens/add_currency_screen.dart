import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/currency.dart';
import '../view_models/converter_view_model.dart';
import '../widgets/currency_tile.dart';
import '../widgets/primary_button.dart';

/// Tap a currency to add it. Tap one with a tick to remove it.
class AddCurrencyScreen extends StatefulWidget {
  const AddCurrencyScreen({required this.viewModel, super.key});

  final ConverterViewModel viewModel;

  @override
  State<AddCurrencyScreen> createState() => _AddCurrencyScreenState();
}

class _AddCurrencyScreenState extends State<AddCurrencyScreen> {
  String _query = '';

  void _onTap(String code) {
    if (widget.viewModel.isAdded(code)) {
      widget.viewModel.remove(code);
    } else {
      widget.viewModel.add(code);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final matches = currencies.where((c) => c.matches(_query)).toList();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppShape.gutter),
          child: Column(
            children: [
              TextField(
                onChanged: (query) => setState(() => _query = query),
                autocorrect: false,
                textInputAction: TextInputAction.search,
                style: AppText.body.copyWith(fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Search currency',
                  hintStyle: TextStyle(color: AppColors.soft),
                  filled: true,
                  fillColor: AppColors.field,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppShape.radius,
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: matches.isEmpty
                    ? Center(
                        child: Text(
                          'No match. Try a code like USD.',
                          style: AppText.body.copyWith(color: AppColors.soft),
                        ),
                      )
                    : ListenableBuilder(
                        listenable: widget.viewModel,
                        builder: (context, _) => ListView.builder(
                          itemCount: matches.length,
                          itemBuilder: (context, index) =>
                              _buildTile(matches[index]),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Close',
                icon: Icons.close,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile(Currency currency) {
    final isAdded = widget.viewModel.isAdded(currency.code);
    // The last currency stays, so the main page is never empty.
    final isLocked = isAdded && !widget.viewModel.canRemove;
    return CurrencyTile(
      currency: currency,
      isSelected: isAdded,
      showAdd: true,
      onTap: isLocked ? null : () => _onTap(currency.code),
    );
  }
}
