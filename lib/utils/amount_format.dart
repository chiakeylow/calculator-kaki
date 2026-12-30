import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

const _maxWholeDigits = 9;

/// 1234.5 becomes "1,234.50".
String formatAmount(double value, int decimals) =>
    NumberFormat.decimalPatternDigits(locale: 'en_US', decimalDigits: decimals)
        .format(value);

/// Four useful digits: 3.201, 0.3124 or 162.0. Large rates get commas.
String formatRate(double rate) =>
    rate >= 1000 ? formatAmount(rate, 0) : rate.toStringAsPrecision(4);

/// A value ready for editing, with no commas or spare zeros: 24.50 is "24.5".
String editableAmount(double value, int decimals) {
  final text = value.toStringAsFixed(decimals);
  if (!text.contains('.')) return text;
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Keeps only a valid amount: digits, one point, and [decimals] places.
String cleanAmount(String text, int decimals) {
  final digits = text.replaceAll(RegExp('[^0-9.]'), '');
  final point = digits.indexOf('.');
  var whole = point < 0 ? digits : digits.substring(0, point);
  whole = whole.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  if (whole.length > _maxWholeDigits) {
    whole = whole.substring(0, _maxWholeDigits);
  }
  if (point < 0 || decimals == 0) return whole;

  var rest = digits.substring(point + 1).replaceAll('.', '');
  if (rest.length > decimals) rest = rest.substring(0, decimals);
  return '${whole.isEmpty ? '0' : whole}.$rest';
}

/// "1234.5" becomes "1,234.5". Works while the person is still typing.
String groupAmount(String clean) {
  final point = clean.indexOf('.');
  final whole = point < 0 ? clean : clean.substring(0, point);
  final rest = point < 0 ? '' : clean.substring(point);
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '$grouped$rest';
}

/// Smaller text for longer amounts, so they stay on one line.
double amountFontSize(String text, {required bool isActive}) {
  final size = switch (text.length) {
    <= 8 => 42.0,
    <= 11 => 32.0,
    <= 15 => 24.0,
    _ => 18.0,
  };
  return isActive || size < 34 ? size : 34;
}

/// Adds commas while typing and keeps the cursor in the right place.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter(this.decimals);

  final int decimals;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    final cursor = newValue.selection.end.clamp(0, text.length);

    // Some phone keyboards only offer a comma as the decimal key.
    final typedComma = text.length == oldValue.text.length + 1 &&
        cursor > 0 &&
        text[cursor - 1] == ',';
    if (typedComma) text = text.replaceRange(cursor - 1, cursor, '.');

    final result = groupAmount(cleanAmount(text, decimals));

    // Keep the same number of digits to the right of the cursor.
    final after = _countDigits(text.substring(cursor));
    var offset = result.length;
    var seen = 0;
    while (offset > 0 && seen < after) {
      offset--;
      if (result[offset] != ',') seen++;
    }
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  static int _countDigits(String text) => text.replaceAll(',', '').length;
}
