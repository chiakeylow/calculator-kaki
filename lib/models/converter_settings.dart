import 'package:flutter/foundation.dart';

import 'currency.dart';

/// What the app remembers between openings.
@immutable
class ConverterSettings {
  const ConverterSettings({
    this.codes = const ['MYR', 'SGD', 'USD', 'EUR'],
    this.pins = const [],
    this.typedCode = 'MYR',
    this.typedText = '1',
  });

  /// Falls back to the defaults if the saved data is empty or out of date.
  factory ConverterSettings.fromJson(Map<String, dynamic> json) {
    const defaults = ConverterSettings();
    List<String> known(Object? value) => value is List<dynamic>
        ? value.whereType<String>().where(isSupported).toSet().toList()
        : const [];

    final codes = known(json['codes']);
    if (codes.isEmpty) return defaults;
    final typedCode = json['typedCode'];
    final typedText = json['typedText'];
    final valid = typedCode is String &&
        isSupported(typedCode) &&
        typedText is String;
    return ConverterSettings(
      codes: codes,
      pins: known(json['pins']).where(codes.contains).toList(),
      typedCode: valid ? typedCode : codes.first,
      typedText: valid ? typedText : defaults.typedText,
    );
  }

  final List<String> codes;
  final List<String> pins;

  /// The last amount the person typed, and its currency.
  final String typedCode;
  final String typedText;

  Map<String, dynamic> toJson() => {
        'codes': codes,
        'pins': pins,
        'typedCode': typedCode,
        'typedText': typedText,
      };
}
