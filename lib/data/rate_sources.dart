import '../models/currency.dart';
import '../models/rate_history.dart';
import '../models/rate_table.dart';

/// One free API with no key. Converts its JSON into our own [RateTable].
abstract interface class RateSource {
  Uri get url;

  /// Throws a [FormatException] if the reply is not what we expect.
  RateTable parse(Object? json, DateTime now);
}

/// Reply: [{"date":"2026-12-28","base":"USD","quote":"EUR","rate":0.93}, ...]
class FrankfurterSource implements RateSource {
  const FrankfurterSource();

  static const _host = 'api.frankfurter.dev';
  static const _path = '/v2/rates';

  @override
  Uri get url => Uri.https(_host, _path, {
        'base': 'USD',
        'quotes': [
          for (final c in currencies)
            if (c.code != 'USD') c.code,
        ].join(','),
      });

  @override
  RateTable parse(Object? json, DateTime now) {
    final rates = <String, double>{};
    DateTime? oldest;
    for (final (:date, :quote, :rate) in _rows(json)) {
      if (!isSupported(quote)) continue;
      rates[quote] = rate;
      // Each currency has its own date. Show the oldest, to stay honest.
      if (oldest == null || date.isBefore(oldest)) oldest = date;
    }
    return RateTable(
      rates: rates,
      updatedAt: oldest ?? now,
      fetchedAt: now,
      source: 'Frankfurter',
    );
  }

  Uri historyUrl(String from, String to, HistoryRange range, DateTime now) =>
      Uri.https(_host, _path, {
        'base': from,
        'quotes': to,
        'from': range.startFrom(now).toIso8601String().substring(0, 10),
        if (!range.isDaily) 'group': 'month',
      });

  RateHistory parseHistory(Object? json, DateTime now) {
    final points = [
      for (final row in _rows(json)) RatePoint(row.date, row.rate),
    ]..sort((a, b) => a.date.compareTo(b.date));
    return RateHistory(points: points, fetchedAt: now);
  }

  static Iterable<({DateTime date, String quote, double rate})> _rows(
    Object? json,
  ) sync* {
    if (json is! List<dynamic>) {
      throw const FormatException('Frankfurter: not a list');
    }
    for (final row in json) {
      if (row
          case {
            'date': final String date,
            'quote': final String quote,
            'rate': final num rate,
          } when rate > 0) {
        yield (date: _utcDate(date), quote: quote, rate: rate.toDouble());
      }
    }
  }
}

/// Reply: {"result":"success","time_last_update_unix":17983,"rates":{...}}
///
/// Its terms require a visible link. See [RateCredit].
class ExchangeRateApiSource implements RateSource {
  const ExchangeRateApiSource();

  static const name = 'ExchangeRate-API';

  @override
  Uri get url => Uri.https('open.er-api.com', '/v6/latest/USD');

  @override
  RateTable parse(Object? json, DateTime now) {
    if (json
        case {
          'result': 'success',
          'time_last_update_unix': final int seconds,
          'rates': final Map<String, dynamic> rates,
        }) {
      return RateTable(
        rates: _toDoubles(rates),
        updatedAt:
            DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true),
        fetchedAt: now,
        source: name,
      );
    }
    throw const FormatException('$name: unexpected reply');
  }
}

/// Reply: {"date":"2026-12-28","usd":{"eur":0.93,"myr":4.15}}
class CurrencyApiSource implements RateSource {
  const CurrencyApiSource();

  @override
  Uri get url => Uri.https(
        'latest.currency-api.pages.dev',
        '/v1/currencies/usd.min.json',
      );

  @override
  RateTable parse(Object? json, DateTime now) {
    if (json
        case {
          'date': final String date,
          'usd': final Map<String, dynamic> rates,
        }) {
      return RateTable(
        rates: _toDoubles(rates),
        updatedAt: _utcDate(date),
        fetchedAt: now,
        source: 'Currency API',
      );
    }
    throw const FormatException('Currency API: unexpected reply');
  }
}

/// The link a source requires us to show next to its rates.
class RateCredit {
  const RateCredit(this.text, this.url);

  final String text;
  final String url;

  static RateCredit? forSource(String source) =>
      source == ExchangeRateApiSource.name
          ? const RateCredit(
              'Rates By Exchange Rate API',
              'https://www.exchangerate-api.com',
            )
          : null;
}

DateTime _utcDate(String date) => DateTime.parse('${date}T00:00:00Z');

Map<String, double> _toDoubles(Map<String, dynamic> json) => {
      for (final MapEntry(:key, :value) in json.entries)
        if (value is num) key.toUpperCase(): value.toDouble(),
    };
