import 'package:flutter/foundation.dart';

@immutable
class Currency {
  const Currency(this.code, this.name, this.places, {this.decimals = 2});

  final String code;
  final String name;

  /// Countries people may search for.
  final String places;

  /// Digits shown after the decimal point.
  final int decimals;

  bool matches(String query) =>
      '$code $name $places'.toLowerCase().contains(query.trim().toLowerCase());
}

/// Every currency the app supports. To add one, add a line here and check that
/// all sources in rate_sources.dart return it.
const currencies = <Currency>[
  Currency('MYR', 'Malaysian ringgit', 'Malaysia'),
  Currency('SGD', 'Singapore dollar', 'Singapore'),
  Currency('USD', 'US dollar', 'United States America'),
  Currency('EUR', 'Euro', 'Europe Germany France Italy Spain'),
  Currency('JPY', 'Japanese yen', 'Japan', decimals: 0),
  Currency('THB', 'Thai baht', 'Thailand'),
  Currency('IDR', 'Indonesian rupiah', 'Indonesia', decimals: 0),
  Currency('GBP', 'British pound', 'United Kingdom England'),
  Currency('AUD', 'Australian dollar', 'Australia'),
  Currency('CNY', 'Chinese yuan', 'China'),
  Currency('HKD', 'Hong Kong dollar', 'Hong Kong'),
  Currency('KRW', 'South Korean won', 'Korea', decimals: 0),
  Currency('TWD', 'New Taiwan dollar', 'Taiwan'),
  Currency('INR', 'Indian rupee', 'India'),
  Currency('PHP', 'Philippine peso', 'Philippines'),
  Currency('VND', 'Vietnamese dong', 'Vietnam', decimals: 0),
];

final Map<String, Currency> _byCode = {for (final c in currencies) c.code: c};

bool isSupported(String code) => _byCode.containsKey(code);

Currency currencyOf(String code) => _byCode[code]!;
