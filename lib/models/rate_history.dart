import 'package:flutter/foundation.dart';

enum HistoryRange {
  month('1M', '1 month', isDaily: true),
  year('1Y', '1 year', isDaily: false),
  fiveYears('5Y', '5 years', isDaily: false);

  const HistoryRange(this.label, this.words, {required this.isDaily});

  final String label;
  final String words;

  /// Daily rates when true, monthly averages when false.
  final bool isDaily;

  DateTime startFrom(DateTime now) => switch (this) {
        month => DateTime.utc(now.year, now.month - 1, now.day),
        year => DateTime.utc(now.year - 1, now.month),
        fiveYears => DateTime.utc(now.year - 5, now.month),
      };
}

@immutable
class RatePoint {
  const RatePoint(this.date, this.rate);

  final DateTime date;
  final double rate;
}

@immutable
class RateHistory {
  RateHistory({required List<RatePoint> points, required this.fetchedAt})
      : points = List.unmodifiable(points) {
    if (points.length < 2) {
      throw const FormatException('Not enough history to draw a chart');
    }
  }

  factory RateHistory.fromJson(Map<String, dynamic> json) => RateHistory(
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
        points: [
          for (final point in json['points'] as List<dynamic>)
            RatePoint(
              DateTime.parse((point as List<dynamic>)[0] as String),
              (point[1] as num).toDouble(),
            ),
        ],
      );

  /// Oldest first.
  final List<RatePoint> points;
  final DateTime fetchedAt;

  Map<String, dynamic> toJson() => {
        'fetchedAt': fetchedAt.toIso8601String(),
        'points': [
          for (final p in points) [p.date.toIso8601String(), p.rate],
        ],
      };
}
