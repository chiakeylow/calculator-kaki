import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/rate_history.dart';
import '../models/rate_table.dart';
import 'key_value_store.dart';
import 'rate_sources.dart';

/// Thrown when no source answers and nothing is saved on the phone.
class RatesUnavailable implements Exception {
  const RatesUnavailable(this.reasons);

  final List<String> reasons;

  @override
  String toString() => 'RatesUnavailable: ${reasons.join(' | ')}';
}

/// Rates, and whether they are old ones because every source failed.
typedef RateUpdate = ({RateTable table, bool isOffline});

abstract interface class RateRepository {
  /// Rates saved on the phone, or null the first time.
  Future<RateTable?> saved();

  /// The newest rates available.
  Future<RateUpdate> latest();

  Future<RateHistory> history(String from, String to, HistoryRange range);
}

/// Calls the free APIs directly and switches to the next when one fails.
class RemoteRateRepository implements RateRepository {
  RemoteRateRepository({
    required http.Client client,
    required KeyValueStore store,
    this.sources = const [
      FrankfurterSource(),
      ExchangeRateApiSource(),
      CurrencyApiSource(),
    ],
    DateTime Function()? clock,
  })  : _client = client,
        _store = store,
        _clock = clock ?? DateTime.now;

  static const _ratesKey = 'rates_v1';
  static const _timeout = Duration(seconds: 5);
  static const _ratesMaxAge = Duration(hours: 1);
  static const _historyMaxAge = Duration(hours: 12);
  static const _oldestAllowed = Duration(days: 10);
  static const _historySource = FrankfurterSource();

  final http.Client _client;
  final KeyValueStore _store;
  final List<RateSource> sources;
  final DateTime Function() _clock;

  DateTime get _now => _clock().toUtc();

  @override
  Future<RateTable?> saved() => _readSaved(_ratesKey, RateTable.fromJson);

  @override
  Future<RateUpdate> latest() async {
    final old = await saved();
    if (old != null && _isFresh(old.fetchedAt, _ratesMaxAge)) {
      return (table: old, isOffline: false);
    }

    final reasons = <String>[];
    for (final source in sources) {
      try {
        final table = source.parse(await _getJson(source.url), _now);
        if (_now.difference(table.updatedAt) > _oldestAllowed) {
          throw FormatException('Rates are too old: ${table.updatedAt}');
        }
        await _store.write(_ratesKey, table.toJson());
        return (table: table, isOffline: false);
      } on Exception catch (error) {
        reasons.add('${source.url.host}: $error');
      }
    }

    if (old != null) return (table: old, isOffline: true);
    throw RatesUnavailable(reasons);
  }

  @override
  Future<RateHistory> history(
    String from,
    String to,
    HistoryRange range,
  ) async {
    final key = 'history_v1_${from}_${to}_${range.name}';
    final old = await _readSaved(key, RateHistory.fromJson);
    if (old != null && _isFresh(old.fetchedAt, _historyMaxAge)) return old;

    try {
      final url = _historySource.historyUrl(from, to, range, _now);
      final history = _historySource.parseHistory(await _getJson(url), _now);
      await _store.write(key, history.toJson());
      return history;
    } on Exception catch (error) {
      if (old != null) return old;
      throw RatesUnavailable(['history: $error']);
    }
  }

  bool _isFresh(DateTime fetchedAt, Duration maxAge) {
    final age = _now.difference(fetchedAt);
    return !age.isNegative && age < maxAge;
  }

  Future<Object?> _getJson(Uri url) async {
    final response = await _client.get(url).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', url);
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<T?> _readSaved<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final json = await _store.read(key);
    if (json == null) return null;
    try {
      return fromJson(json);
    } on FormatException {
      return null;
    } on TypeError {
      return null; // Saved by an older version of the app: download again.
    }
  }
}
