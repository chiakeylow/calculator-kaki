import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../utils/chart_scale.dart';

/// A line chart. Touch or drag to look at an earlier point.
class HistoryChart extends StatelessWidget {
  const HistoryChart({
    required this.values,
    required this.selected,
    required this.onSelected,
    required this.semanticLabel,
    super.key,
  });

  static const labelWidth = 60.0;

  final List<double> values;
  final int? selected;

  /// Called with null when the finger lifts.
  final ValueChanged<int?> onSelected;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox(
        height: 240,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final plotWidth = constraints.maxWidth - labelWidth;
            void select(Offset position) {
              final share = (position.dx / plotWidth).clamp(0.0, 1.0);
              onSelected((share * (values.length - 1)).round());
            }

            void clear() => onSelected(null);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => select(details.localPosition),
              onTapUp: (_) => clear(),
              onTapCancel: clear,
              onHorizontalDragStart: (details) =>
                  select(details.localPosition),
              onHorizontalDragUpdate: (details) =>
                  select(details.localPosition),
              onHorizontalDragEnd: (_) => clear(),
              onHorizontalDragCancel: clear,
              child: CustomPaint(
                size: Size.infinite,
                painter: _ChartPainter(
                  values: values,
                  selected: selected,
                  scale: ChartScale.covering(values),
                  labelStyle: DefaultTextStyle.of(context)
                      .style
                      .merge(AppText.small)
                      .copyWith(color: AppColors.soft),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.values,
    required this.selected,
    required this.scale,
    required this.labelStyle,
  });

  final List<double> values;
  final int? selected;
  final ChartScale scale;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - HistoryChart.labelWidth;
    double x(int index) => index / (values.length - 1) * width;
    double y(double value) => size.height * (1 - scale.position(value));

    final grid = Paint()
      ..color = AppColors.grid
      ..strokeWidth = 1;
    for (final tick in scale.ticks) {
      final top = y(tick);
      canvas.drawLine(Offset(0, top), Offset(width, top), grid);
      final label = TextPainter(
        text: TextSpan(
          text: tick.toStringAsFixed(scale.decimals),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(size.width - label.width, top - label.height / 2),
      );
      label.dispose();
    }

    final line = Path()..moveTo(0, y(values.first));
    for (var i = 1; i < values.length; i++) {
      line.lineTo(x(i), y(values[i]));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final index = selected ?? values.length - 1;
    final dot = Offset(x(index), y(values[index]));
    if (selected != null) {
      canvas.drawLine(
        Offset(dot.dx, 0),
        Offset(dot.dx, size.height),
        Paint()
          ..color = AppColors.soft
          ..strokeWidth = 1,
      );
    }
    canvas
      ..save()
      ..translate(dot.dx, dot.dy)
      ..rotate(AppShape.brandDotAngle)
      ..drawRect(
        Rect.fromCenter(center: Offset.zero, width: 22, height: 22),
        Paint()..color = AppColors.background,
      )
      ..drawRect(
        Rect.fromCenter(center: Offset.zero, width: 16, height: 16),
        Paint()..color = AppColors.brandOrange,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.selected != selected;
}
