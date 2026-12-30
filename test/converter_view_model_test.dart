import 'package:currency/models/converter_settings.dart';
import 'package:currency/view_models/converter_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _settings = ConverterSettings(
  codes: ['MYR', 'SGD', 'USD'],
  typedText: '3',
);

Future<ConverterViewModel> _open({
  FakeSettings? settings,
  FakeRates? rates,
}) async {
  final viewModel = ConverterViewModel(
    rates: rates ?? FakeRates(),
    settings: settings ?? FakeSettings(_settings),
  );
  addTearDown(viewModel.dispose);
  await viewModel.open();
  return viewModel;
}

void main() {
  test('converts every currency from the one being typed', () async {
    final viewModel = await _open();
    expect(viewModel.amountText('MYR'), '3');
    expect(viewModel.amountText('SGD'), '0.94');

    viewModel
      ..activate('SGD')
      ..type('12.5');
    expect(viewModel.amountText('MYR'), '40.01');
  });

  test('moving between currencies never changes an amount', () async {
    final viewModel = await _open();
    for (final code in ['SGD', 'USD', 'SGD', 'MYR']) {
      viewModel.activate(code);
    }
    expect(viewModel.amountText('MYR'), '3');
  });

  test('pins go first', () async {
    final viewModel = await _open();
    viewModel.togglePin('USD');
    expect(viewModel.codes, ['USD', 'MYR', 'SGD']);
    viewModel.togglePin('USD');
    expect(viewModel.codes, ['MYR', 'SGD', 'USD']);
  });

  test('the last currency cannot be removed', () async {
    final viewModel = await _open();
    viewModel
      ..remove('MYR')
      ..remove('SGD')
      ..remove('USD');
    expect(viewModel.codes, ['USD']);
    expect(viewModel.activeCode, 'USD');
  });

  test('remembers changes', () async {
    final settings = FakeSettings(_settings);
    final viewModel = await _open(settings: settings);
    viewModel
      ..add('JPY')
      ..type('50');

    final reopened = await _open(settings: settings);
    expect(reopened.codes, ['MYR', 'SGD', 'USD', 'JPY']);
    expect(reopened.amountText('MYR'), '50');
  });

  test('shows an error only when there are no rates at all', () async {
    final rates = FakeRates(isDown: true);
    final viewModel = await _open(rates: rates);
    expect(viewModel.status, ConverterStatus.unavailable);

    rates.isDown = false;
    await viewModel.retry();
    expect(viewModel.status, ConverterStatus.ready);

    final offline =
        await _open(rates: FakeRates(table: testTable(), isDown: true));
    expect(offline.status, ConverterStatus.ready);
    expect(offline.isOffline, isTrue);
  });
}
