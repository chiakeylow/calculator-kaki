import 'dart:math' as math;

/// A tidy vertical scale (like 3.0, 3.2, 3.4) that covers every value.
class ChartScale {
  const ChartScale._(this.ticks, this.decimals);

  factory ChartScale.covering(Iterable<double> values) {
    var low = values.reduce(math.min);
    var high = values.reduce(math.max);
    if (high - low < high.abs() * 1e-6) {
      // A flat line still needs some height.
      final pad = high == 0 ? 1.0 : high.abs() * 0.01;
      low -= pad;
      high += pad;
    }

    final rough = (high - low) / 3;
    final exponent = (math.log(rough) / math.ln10).floor();
    final magnitude = math.pow(10, exponent).toDouble();
    final step = const [1, 2, 5, 10]
        .map((factor) => factor * magnitude)
        .firstWhere((step) => step >= rough, orElse: () => 10 * magnitude);

    final first = (low / step).floor();
    final last = (high / step).ceil();
    return ChartScale._(
      [for (var i = first; i <= last; i++) i * step],
      math.max(0, -(math.log(step) / math.ln10 + 1e-9).floor()),
    );
  }

  final List<double> ticks;

  /// Decimal places needed to show the ticks.
  final int decimals;

  /// 0 at the lowest tick, 1 at the highest.
  double position(double value) =>
      (value - ticks.first) / (ticks.last - ticks.first);
}
