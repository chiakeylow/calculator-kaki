import 'package:flutter/foundation.dart';

import 'currency.dart';

/// One set of rates: how much of each currency 1 USD buys.
///
/// Every API is converted into this, so the app never depends on one provider.
@immutable
class RateTable {
  const RateTable._({
    required this.rates,
    required this.updatedAt,
    required this.fetchedAt,
    required this.source,
  });

  /// Throws a [FormatException] if anything is missing or looks wrong, so the
  /// next source is tried instead.
  factory RateTable({
    required Map<String, double> rates,
    required DateTime updatedAt,
    required DateTime fetchedAt,
    required String source,
  }) {
    final clean = <String, double>{};
    for (final currency in currencies) {
      final code = currency.code;
      final rate = code == 'USD' ? 1.0 : rates[code];
      if (rate == null || !rate.isFinite || rate <= 0) {
        throw FormatException('$source: missing or bad rate for $code');
      }
      clean[code] = rate;
    }
    return RateTable._(
      rates: Map.unmodifiable(clean),
      updatedAt: updatedAt,
      fetchedAt: fetchedAt,
      source: source,
    );
  }

  factory RateTable.fromJson(Map<String, dynamic> json) => RateTable(
        rates: {
          for (final entry in (json['rates'] as Map<String, dynamic>).entries)
            entry.key: (entry.value as num).toDouble(),
        },
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
        source: json['source'] as String,
      );

  final Map<String, double> rates;

  /// When the source says the rates are from.
  final DateTime updatedAt;

  /// When this phone downloaded them.
  final DateTime fetchedAt;

  final String source;

  double convert(double amount, {required String from, required String to}) =>
      amount * rates[to]! / rates[from]!;

  Map<String, dynamic> toJson() => {
        'rates': rates,
        'updatedAt': updatedAt.toIso8601String(),
        'fetchedAt': fetchedAt.toIso8601String(),
        'source': source,
      };
}
