import 'dart:convert';

import 'package:currency/data/rate_repository.dart';
import 'package:currency/data/rate_sources.dart';
import 'package:currency/models/currency.dart';
import 'package:currency/models/rate_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

const _frankfurter = 'api.frankfurter.dev';
const _exchangeRateApi = 'open.er-api.com';
const _currencyApi = 'latest.currency-api.pages.dev';

Object _reply(Uri url) => switch (url.host) {
      _frankfurter when url.queryParameters.containsKey('from') => [
          {'date': '2026-12-01', 'base': 'SGD', 'quote': 'MYR', 'rate': 3.21},
          {'date': '2021-12-01', 'base': 'SGD', 'quote': 'MYR', 'rate': 3.08},
        ],
      _frankfurter => [
          for (final MapEntry(:key, :value) in usdRates.entries)
            {'date': '2026-12-28', 'base': 'USD', 'quote': key, 'rate': value},
        ],
      _exchangeRateApi => {
          'result': 'success',
          'time_last_update_unix': 1798416000,
          'rates': {'USD': 1, ...usdRates},
        },
      _ => {
          'date': '2026-12-28',
          'usd': {
            for (final MapEntry(:key, :value) in usdRates.entries)
              key.toLowerCase(): value,
          },
        },
    };

RemoteRateRepository _repository({
  MemoryStore? store,
  Set<String> down = const {},
  List<Uri>? calls,
  DateTime? now,
}) =>
    RemoteRateRepository(
      store: store ?? MemoryStore(),
      clock: () => now ?? testNow,
      client: MockClient((request) async {
        calls?.add(request.url);
        return down.contains(request.url.host)
            ? http.Response('error', 500)
            : http.Response(jsonEncode(_reply(request.url)), 200);
      }),
    );

void main() {
  test('every source becomes the same model', () {
    const sources = <RateSource>[
      FrankfurterSource(),
      ExchangeRateApiSource(),
      CurrencyApiSource(),
    ];
    for (final source in sources) {
      final json = jsonDecode(jsonEncode(_reply(source.url)));
      final table = source.parse(json, testNow);
      expect(table.rates.keys, currencies.map((c) => c.code));
      expect(table.convert(3, from: 'MYR', to: 'SGD'), closeTo(0.9372, 1e-4));
    }
  });

  test('switches to the next source when one fails', () async {
    final first = await _repository().latest();
    expect(first.table.source, 'Frankfurter');
    expect(RateCredit.forSource(first.table.source), isNull);

    final second = await _repository(down: {_frankfurter}).latest();
    expect(second.table.source, 'ExchangeRate-API');
    expect(RateCredit.forSource(second.table.source), isNotNull);

    final third =
        await _repository(down: {_frankfurter, _exchangeRateApi}).latest();
    expect(third.table.source, 'Currency API');
    expect(third.isOffline, isFalse);
  });

  test('a missing currency counts as a failure', () {
    final rows = (_reply(const FrankfurterSource().url) as List<Object>)
        .where((row) => (row as Map<String, Object>)['quote'] != 'MYR')
        .toList();
    expect(
      () => const FrankfurterSource().parse(rows, testNow),
      throwsFormatException,
    );
  });

  test('keeps saved rates when every source is down', () async {
    final store = MemoryStore();
    await _repository(store: store).latest();
    final later = await _repository(
      store: store,
      down: {_frankfurter, _exchangeRateApi, _currencyApi},
      now: testNow.add(const Duration(hours: 2)),
    ).latest();
    expect(later.isOffline, isTrue);
    expect(later.table.source, 'Frankfurter');
  });

  test('fails only when nothing is saved', () {
    expect(
      _repository(down: {_frankfurter, _exchangeRateApi, _currencyApi})
          .latest(),
      throwsA(isA<RatesUnavailable>()),
    );
  });

  test('does not download again within the hour', () async {
    final store = MemoryStore();
    final calls = <Uri>[];
    await _repository(store: store, calls: calls).latest();
    await _repository(store: store, calls: calls).latest();
    expect(calls, hasLength(1));
  });

  test('loads five years of history, oldest first, and saves it', () async {
    final store = MemoryStore();
    final calls = <Uri>[];
    final repository = _repository(store: store, calls: calls);
    final history =
        await repository.history('SGD', 'MYR', HistoryRange.fiveYears);
    await repository.history('SGD', 'MYR', HistoryRange.fiveYears);

    expect(history.points.first.rate, 3.08);
    expect(calls, hasLength(1));
    expect(calls.single.queryParameters, {
      'base': 'SGD',
      'quotes': 'MYR',
      'from': '2021-12-01',
      'group': 'month',
    });
  });
}
