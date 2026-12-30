import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/rate_repository.dart';
import '../models/currency.dart';
import '../models/rate_history.dart';
import '../models/rate_table.dart';
import '../utils/amount_format.dart';
import '../view_models/history_view_model.dart';
import '../widgets/currency_tile.dart';
import '../widgets/history_chart.dart';
import '../widgets/primary_button.dart';

enum _Side { from, to }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    required this.rates,
    required this.table,
    required this.from,
    required this.to,
    super.key,
  });

  final RateRepository rates;
  final RateTable table;
  final String from;
  final String to;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final HistoryViewModel _viewModel;

  /// The side whose currency is being chosen, if any.
  _Side? _choosing;

  @override
  void initState() {
    super.initState();
    _viewModel = HistoryViewModel(
      rates: widget.rates,
      table: widget.table,
      from: widget.from,
      to: widget.to,
    );
    unawaited(_viewModel.load());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _toggleChoosing(_Side side) =>
      setState(() => _choosing = _choosing == side ? null : side);

  void _choose(_Side side, String code) {
    setState(() => _choosing = null);
    unawaited(
      switch (side) {
        _Side.from => _viewModel.setFrom(code),
        _Side.to => _viewModel.setTo(code),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppShape.gutter),
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final choosing = _choosing;
              return Column(
                children: [
                  _buildPair(),
                  Expanded(
                    child: choosing == null
                        ? _buildHistory()
                        : _buildChoices(choosing),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Close',
                    icon: Icons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPair() {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _buildSide(_Side.from, _viewModel.from),
          ),
        ),
        IconButton(
          onPressed: () {
            setState(() => _choosing = null);
            unawaited(_viewModel.swap());
          },
          tooltip: 'Swap currencies',
          icon: const Icon(Icons.swap_horiz),
          style: IconButton.styleFrom(
            fixedSize: const Size.square(52),
            backgroundColor: AppColors.field,
            foregroundColor: AppColors.brandOrange,
          ),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _buildSide(_Side.to, _viewModel.to),
          ),
        ),
      ],
    );
  }

  Widget _buildSide(_Side side, String code) {
    return Semantics(
      button: true,
      expanded: _choosing == side,
      hint: 'Changes the currency',
      child: InkWell(
        onTap: () => _toggleChoosing(side),
        borderRadius: AppShape.radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(code, style: AppText.code),
              const Icon(Icons.expand_more),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoices(_Side side) {
    final current = side == _Side.from ? _viewModel.from : _viewModel.to;
    return ListView(
      children: [
        for (final currency in currencies)
          CurrencyTile(
            currency: currency,
            isSelected: currency.code == current,
            onTap: () => _choose(side, currency.code),
          ),
      ],
    );
  }

  Widget _buildHistory() {
    final to = _viewModel.to;
    final soft = AppText.body.copyWith(color: AppColors.soft);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('1 ${_viewModel.from} =', style: soft),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                text: formatRate(_viewModel.shownRate),
                style: AppText.headline,
                children: [
                  TextSpan(
                    text: '  $to',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(_caption(), style: soft),
          const SizedBox(height: 40),
          switch (_viewModel.status) {
            HistoryStatus.loading => const SizedBox(
                height: 276,
                child: Center(child: CircularProgressIndicator()),
              ),
            HistoryStatus.unavailable => _buildUnavailable(soft),
            HistoryStatus.ready => _buildChart(),
          },
          const SizedBox(height: 32),
          _buildRanges(),
        ],
      ),
    );
  }

  Widget _buildUnavailable(TextStyle style) {
    return SizedBox(
      height: 276,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Connect to load this chart', style: style),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => unawaited(_viewModel.load()),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart() {
    final points = _viewModel.points;
    final small = AppText.small.copyWith(color: AppColors.soft);
    final rate = formatRate(_viewModel.currentRate);
    return Column(
      children: [
        HistoryChart(
          values: [for (final point in points) point.rate],
          selected: _viewModel.selected,
          onSelected: _viewModel.select,
          semanticLabel: '1 ${_viewModel.from} is $rate ${_viewModel.to}. '
              '${_changeText()}',
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(right: HistoryChart.labelWidth),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final point in [
                points.first,
                points[points.length ~/ 2],
                points.last,
              ])
                Flexible(
                  child: Text(
                    _formatDate(point.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRanges() {
    return Row(
      children: [
        for (final range in HistoryRange.values)
          Expanded(
            child: Semantics(
              selected: range == _viewModel.range,
              child: TextButton(
                onPressed: () => unawaited(_viewModel.setRange(range)),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  shape: const StadiumBorder(),
                  backgroundColor:
                      range == _viewModel.range ? AppColors.active : null,
                  foregroundColor: range == _viewModel.range
                      ? AppColors.onActive
                      : AppColors.soft,
                  textStyle: AppText.body.copyWith(
                    fontFamily: 'Baloo 2',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(range.label, semanticsLabel: range.words),
              ),
            ),
          ),
      ],
    );
  }

  String _caption() {
    final selected = _viewModel.selected;
    if (selected == null) return _changeText();
    final date = _formatDate(_viewModel.points[selected].date);
    return _viewModel.range.isDaily ? date : '$date average';
  }

  String _changeText() {
    final change = _viewModel.changePercent;
    if (change == null) return '';
    final direction = change >= 0 ? 'Up' : 'Down';
    return '$direction ${change.abs().toStringAsFixed(1)}% '
        'in ${_viewModel.range.words}';
  }

  String _formatDate(DateTime date) =>
      DateFormat(_viewModel.range.isDaily ? 'd MMM' : 'MMM yyyy').format(date);
}
