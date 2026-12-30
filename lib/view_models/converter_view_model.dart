import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/rate_repository.dart';
import '../data/settings_repository.dart';
import '../models/converter_settings.dart';
import '../models/currency.dart';
import '../models/rate_table.dart';
import '../utils/amount_format.dart';

enum ConverterStatus { opening, ready, unavailable }

/// State and rules for the main page and the add page.
class ConverterViewModel extends ChangeNotifier {
  ConverterViewModel({
    required RateRepository rates,
    required SettingsRepository settings,
  })  : _rates = rates,
        _settings = settings;

  final RateRepository _rates;
  final SettingsRepository _settings;

  ConverterStatus _status = ConverterStatus.opening;
  RateTable? _table;
  bool _isOffline = false;
  bool _isRefreshing = false;
  bool _isDisposed = false;

  List<String> _codes = const [];
  List<String> _pins = const [];

  // Every amount is worked out from what was last typed, so rounding never
  // builds up when the person moves between currencies.
  String _typedCode = 'MYR';
  String _typedText = '1';

  String _activeCode = 'MYR';
  String _activeText = '1';

  ConverterStatus get status => _status;
  RateTable? get table => _table;
  bool get isOffline => _isOffline;
  String get activeCode => _activeCode;
  bool get canRemove => _codes.length > 1;

  /// Pinned currencies first, then the rest in the order they were added.
  List<String> get codes => [
        ..._pins,
        for (final code in _codes)
          if (!_pins.contains(code)) code,
      ];

  /// The currency compared with [code] when its history opens.
  String partnerFor(String code) {
    if (code != _activeCode) return _activeCode;
    return codes.firstWhere(
      (other) => other != code,
      orElse: () => code == 'USD' ? 'SGD' : 'USD',
    );
  }

  bool isAdded(String code) => _codes.contains(code);
  bool isPinned(String code) => _pins.contains(code);

  String amountText(String code) => code == _activeCode
      ? groupAmount(_activeText)
      : formatAmount(_value(code), currencyOf(code).decimals);

  Future<void> open() async {
    final settings = await _settings.load();
    _codes = settings.codes;
    _pins = settings.pins;
    _typedCode = settings.typedCode;
    _typedText = settings.typedText;
    final saved = await _rates.saved();
    if (_table == null && saved != null) {
      // Show saved rates at once, then look for newer ones.
      _table = saved;
      _showSavedAmount();
      _status = ConverterStatus.ready;
      _notify();
    }
    await refresh();
  }

  Future<void> refresh() async {
    // Nothing to refresh until open() has loaded the list.
    if (_isRefreshing || _codes.isEmpty) return;
    _isRefreshing = true;
    try {
      final update = await _rates.latest();
      final isFirst = _table == null;
      _table = update.table;
      _isOffline = update.isOffline;
      if (isFirst) _showSavedAmount();
      _status = ConverterStatus.ready;
    } on RatesUnavailable catch (error) {
      debugPrint('$error');
      _status = ConverterStatus.unavailable;
    } finally {
      _isRefreshing = false;
      _notify();
    }
  }

  Future<void> retry() {
    _status = ConverterStatus.opening;
    _notify();
    return refresh();
  }

  /// Starts editing [code] without changing any amount.
  void activate(String code) {
    if (code == _activeCode) return;
    _setActive(code);
    _notify();
  }

  void type(String text) {
    _activeText = cleanAmount(text, currencyOf(_activeCode).decimals);
    _typedCode = _activeCode;
    _typedText = _activeText;
    _saveAndNotify();
  }

  void add(String code) {
    if (isAdded(code)) return;
    _codes = [..._codes, code];
    _saveAndNotify();
  }

  void remove(String code) {
    if (!canRemove || !isAdded(code)) return;
    _codes = _codes.where((other) => other != code).toList();
    _pins = _pins.where((other) => other != code).toList();
    if (code == _activeCode) _setActive(codes.first);
    _saveAndNotify();
  }

  void togglePin(String code) {
    _pins = isPinned(code)
        ? _pins.where((other) => other != code).toList()
        : [..._pins, code];
    _saveAndNotify();
  }

  void _showSavedAmount() {
    if (_codes.contains(_typedCode)) {
      _activeCode = _typedCode;
      _activeText = _typedText;
    } else {
      _setActive(codes.first);
    }
  }

  void _setActive(String code) {
    _activeCode = code;
    _activeText = editableAmount(_value(code), currencyOf(code).decimals);
  }

  double _value(String code) {
    final amount = double.tryParse(_typedText) ?? 0;
    return _table?.convert(amount, from: _typedCode, to: code) ?? 0;
  }

  void _saveAndNotify() {
    unawaited(
      _settings.save(
        ConverterSettings(
          codes: _codes,
          pins: _pins,
          typedCode: _typedCode,
          typedText: _typedText,
        ),
      ),
    );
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
