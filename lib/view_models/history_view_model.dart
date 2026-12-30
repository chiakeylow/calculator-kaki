import 'package:flutter/foundation.dart';

import '../data/rate_repository.dart';
import '../models/rate_history.dart';
import '../models/rate_table.dart';

enum HistoryStatus { loading, ready, unavailable }

/// State and rules for the history page.
class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel({
    required RateRepository rates,
    required RateTable table,
    required String from,
    required String to,
  })  : _rates = rates,
        _table = table,
        _from = from,
        _to = to;

  final RateRepository _rates;
  final RateTable _table;

  String _from;
  String _to;
  HistoryRange _range = HistoryRange.fiveYears;
  HistoryStatus _status = HistoryStatus.loading;
  RateHistory? _history;
  int? _selected;
  int _request = 0;
  bool _isDisposed = false;

  String get from => _from;
  String get to => _to;
  HistoryRange get range => _range;
  HistoryStatus get status => _status;
  List<RatePoint> get points => _history?.points ?? const [];

  /// The point under the person's finger, if any.
  int? get selected => _selected;

  /// Today's rate, the same one the main page uses.
  double get currentRate => _table.convert(1, from: _from, to: _to);

  double get shownRate =>
      _selected == null ? currentRate : points[_selected!].rate;

  double? get changePercent =>
      points.isEmpty ? null : (currentRate / points.first.rate - 1) * 100;

  Future<void> load() async {
    final request = ++_request;
    _status = HistoryStatus.loading;
    _history = null;
    _selected = null;
    _notify();

    RateHistory? history;
    try {
      history = await _rates.history(_from, _to, _range);
    } on RatesUnavailable catch (error) {
      debugPrint('$error');
    }
    // Ignore a slow reply for a chart that is no longer on screen.
    if (request != _request) return;
    _history = history;
    _status =
        history == null ? HistoryStatus.unavailable : HistoryStatus.ready;
    _notify();
  }

  Future<void> setRange(HistoryRange range) {
    _range = range;
    return load();
  }

  Future<void> swap() {
    (_from, _to) = (_to, _from);
    return load();
  }

  /// Choosing the currency already on the other side swaps the two.
  Future<void> setFrom(String code) {
    if (code == _to) _to = _from;
    _from = code;
    return load();
  }

  Future<void> setTo(String code) {
    if (code == _from) _from = _to;
    _to = code;
    return load();
  }

  void select(int? index) {
    if (index == _selected) return;
    _selected = index;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
