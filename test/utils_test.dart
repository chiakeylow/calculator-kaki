import 'package:currency/utils/amount_format.dart';
import 'package:currency/utils/chart_scale.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats amounts and rates', () {
    expect(formatAmount(13287.4, 0), '13,287');
    expect(formatAmount(0.9372, 2), '0.94');
    expect(formatRate(3.20100), '3.201');
    expect(formatRate(0.312402), '0.3124');
    expect(formatRate(18424), '18,424');
  });

  test('makes an amount ready for editing', () {
    expect(editableAmount(24.5, 2), '24.5');
    expect(editableAmount(100, 2), '100');
    expect(editableAmount(120, 0), '120');
  });

  test('keeps only a valid amount', () {
    expect(cleanAmount('1,234.567', 2), '1234.56');
    expect(cleanAmount('.5', 2), '0.5');
    expect(cleanAmount('007', 2), '7');
    expect(cleanAmount('12.9', 0), '12');
    expect(cleanAmount('12345678901', 2), '123456789');
  });

  group('typing', () {
    String type(String before, String after, {required int cursor}) {
      final value = const AmountInputFormatter(2).formatEditUpdate(
        TextEditingValue(text: before),
        TextEditingValue(
          text: after,
          selection: TextSelection.collapsed(offset: cursor),
        ),
      );
      final offset = value.selection.baseOffset;
      return '${value.text.substring(0, offset)}|'
          '${value.text.substring(offset)}';
    }

    test('adds commas', () => expect(type('123', '1234', cursor: 4), '1,234|'));

    test('keeps the cursor in the middle', () {
      expect(type('1,234', '1,2934', cursor: 4), '12,9|34');
    });

    test('accepts a comma as the decimal key', () {
      expect(type('12', '12,', cursor: 3), '12.|');
    });
  });

  test('chart scale covers the values with tidy steps', () {
    final scale = ChartScale.covering(const [3.0889, 3.5465, 3.2122]);
    expect(scale.decimals, 1);
    expect(scale.ticks.first, closeTo(3.0, 1e-9));
    expect(scale.ticks.last, closeTo(3.6, 1e-9));
  });

  test('chart scale handles a flat line', () {
    final scale = ChartScale.covering(const [2, 2, 2]);
    expect(scale.position(2), inInclusiveRange(0, 1));
  });
}
