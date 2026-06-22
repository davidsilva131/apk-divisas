import 'package:flutter/foundation.dart';

/// Manages calculator state: list of items, current input, IVA toggle.
class CalculatorProvider extends ChangeNotifier {
  final List<double> _items = [];
  String _currentInput = '';
  bool _showIva = false;
  bool _hasError = false;

  List<double> get items => List.unmodifiable(_items);
  String get currentInput => _currentInput;
  bool get showIva => _showIva;
  bool get hasError => _hasError;
  int get itemCount => _items.length;

  /// Subtotal = sum of all items
  double get subtotal => _items.fold(0.0, (a, b) => a + b);

  /// IVA = 16% of subtotal
  double get iva => subtotal * 0.16;

  /// Total = subtotal + IVA (if IVA enabled) or just subtotal
  double get total => _showIva ? subtotal + iva : subtotal;

  /// Returns the current input as a double, or 0 if empty/invalid
  double get currentValue {
    if (_currentInput.isEmpty) return 0.0;
    return double.tryParse(_currentInput) ?? 0.0;
  }

  /// Add a digit to the current input
  void addDigit(String digit) {
    if (_hasError) _hasError = false;

    // Prevent multiple dots
    if (digit == '.') {
      if (_currentInput.contains('.')) return;
      if (_currentInput.isEmpty) {
        _currentInput = '0.';
      } else {
        _currentInput += '.';
      }
    } else {
      // Prevent leading zeros
      if (_currentInput == '0' && digit != '.') {
        _currentInput = digit;
      } else {
        _currentInput += digit;
      }
    }
    notifyListeners();
  }

  /// Delete the last digit from current input
  void deleteDigit() {
    if (_currentInput.isEmpty) return;
    _currentInput = _currentInput.substring(0, _currentInput.length - 1);
    notifyListeners();
  }

  /// Clear the current input only
  void clearInput() {
    _currentInput = '';
    _hasError = false;
    notifyListeners();
  }

  /// Add current input to the items list
  void addItem() {
    if (_currentInput.isEmpty) {
      _hasError = true;
      notifyListeners();
      return;
    }

    final value = double.tryParse(_currentInput);
    if (value == null || value <= 0) {
      _hasError = true;
      notifyListeners();
      return;
    }

    _items.add(value);
    _currentInput = '';
    _hasError = false;
    notifyListeners();
  }

  /// Remove an item at the given index
  void removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  /// Clear everything: items + input
  void clearAll() {
    _items.clear();
    _currentInput = '';
    _hasError = false;
    notifyListeners();
  }

  /// Toggle IVA visibility
  void toggleIva() {
    _showIva = !_showIva;
    notifyListeners();
  }
}
