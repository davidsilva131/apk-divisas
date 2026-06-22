import 'package:flutter/foundation.dart';
import '../models/exchange_rate.dart';
import '../models/conversion_mode.dart';
import '../api/exchange_rate_service.dart';

/// Manages currency conversion state and exchange rate fetching.
class CurrencyProvider extends ChangeNotifier {
  final ExchangeRateService _service = ExchangeRateService();

  ExchangeRate? _rate;
  bool _isLoading = false;
  String? _error;
  ConversionMode _mode = ConversionMode.bsToUsd;
  String _inputValue = '';
  double? _result;

  ExchangeRate? get rate => _rate;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ConversionMode get mode => _mode;
  String get inputValue => _inputValue;
  double? get result => _result;

  String get rateSummary {
    if (_rate == null) return 'Sin datos de tasa';
    return 'USD: Bs. ${ExchangeRate.format(_rate!.usdRate)} • '
        'EUR: Bs. ${ExchangeRate.format(_rate!.eurRate)}';
  }

  String get lastUpdatedText {
    if (_rate == null) return '';
    final diff = DateTime.now().difference(_rate!.lastUpdated);
    if (diff.inMinutes < 1) return 'Actualizado hace segundos';
    if (diff.inMinutes < 60) return 'Actualizado hace ${diff.inMinutes} min';
    return 'Actualizado hace ${diff.inHours} h';
  }

  /// Fetches the latest exchange rates from BDV API.
  Future<void> fetchRates() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final rate = await _service.fetchRates(
      onError: (msg) {
        _error = msg;
      },
    );

    if (rate != null) {
      _rate = rate;
      _error = null;
    } else {
      // _error was already set by onError callback above
      if (_error == null) {
        _error = 'No se pudo obtener las tasas. Verifica tu conexión.';
      }
    }

    _isLoading = false;
    _recalculate();
    notifyListeners();
  }

  void setMode(ConversionMode mode) {
    _mode = mode;
    _recalculate();
    notifyListeners();
  }

  void setInput(String value) {
    _inputValue = value;
    _recalculate();
    notifyListeners();
  }

  void _recalculate() {
    if (_rate == null || _inputValue.isEmpty) {
      _result = null;
      return;
    }

    final input = double.tryParse(_inputValue);
    if (input == null || input < 0) {
      _result = null;
      return;
    }

    switch (_mode) {
      case ConversionMode.bsToUsd:
        _result = input / _rate!.usdRate;
      case ConversionMode.usdToBs:
        _result = input * _rate!.usdRate;
      case ConversionMode.bsToEur:
        _result = input / _rate!.eurRate;
      case ConversionMode.eurToBs:
        _result = input * _rate!.eurRate;
    }
  }
}
