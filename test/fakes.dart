import 'package:currency/data/key_value_store.dart';
import 'package:currency/data/rate_repository.dart';
import 'package:currency/data/settings_repository.dart';
import 'package:currency/models/converter_settings.dart';
import 'package:currency/models/rate_history.dart';
import 'package:currency/models/rate_table.dart';

/// Real rates from 28 December 2026.
const usdRates = <String, double>{
  'MYR': 4.1597,
  'SGD': 1.2995,
  'EUR': 0.93508,
  'JPY': 162.02,
  'THB': 34.01,
  'IDR': 18424,
  'GBP': 0.78221,
  'AUD': 1.5363,
  'CNY': 6.6858,
  'HKD': 7.8456,
  'KRW': 1337,
  'TWD': 33.048,
  'INR': 92.85,
  'PHP': 64.158,
  'VND': 25999,
};

final testNow = DateTime.utc(2026, 12, 28, 8);

RateTable testTable() => RateTable(
      rates: usdRates,
      updatedAt: DateTime.utc(2026, 12, 28),
      fetchedAt: testNow,
      source: 'Frankfurter',
    );

class MemoryStore implements KeyValueStore {
  final values = <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> read(String key) async => values[key];

  @override
  Future<void> write(String key, Map<String, dynamic> value) async =>
      values[key] = value;
}

class FakeSettings implements SettingsRepository {
  FakeSettings([this.settings = const ConverterSettings()]);

  ConverterSettings settings;

  @override
  Future<ConverterSettings> load() async => settings;

  @override
  Future<void> save(ConverterSettings settings) async =>
      this.settings = settings;
}

class FakeRates implements RateRepository {
  FakeRates({this.table, this.isDown = false});

  final RateTable? table;
  bool isDown;

  @override
  Future<RateTable?> saved() async => table;

  @override
  Future<RateUpdate> latest() async {
    if (isDown && table == null) throw const RatesUnavailable(['down']);
    return (table: table ?? testTable(), isOffline: isDown);
  }

  @override
  Future<RateHistory> history(
    String from,
    String to,
    HistoryRange range,
  ) async {
    if (isDown) throw const RatesUnavailable(['down']);
    final rate = testTable().convert(1, from: from, to: to);
    return RateHistory(
      fetchedAt: testNow,
      points: [
        RatePoint(DateTime.utc(2021, 12), rate * 0.8),
        RatePoint(DateTime.utc(2024, 6), rate * 1.1),
        RatePoint(DateTime.utc(2026, 12), rate),
      ],
    );
  }
}
