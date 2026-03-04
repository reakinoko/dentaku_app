class CalculatorEngine {
  String _displayValue = '0';
  double? _storedValue;
  String? _pendingOperator;
  bool _replaceDisplay = false;
  bool _errorState = false;

  String get displayValue => _displayValue;
  bool get isError => _errorState;
  String? get pendingOperator => _pendingOperator;

  void inputDigit(String digit) {
    _resetAfterErrorIfNeeded();

    if (_replaceDisplay || _displayValue == '0') {
      _displayValue = digit;
      _replaceDisplay = false;
      return;
    }

    _displayValue += digit;
  }

  void inputDecimal() {
    _resetAfterErrorIfNeeded();

    if (_replaceDisplay) {
      _displayValue = '0';
      _replaceDisplay = false;
    }

    if (!_displayValue.contains('.')) {
      _displayValue = '$_displayValue.';
    }
  }

  void clearAll() {
    _displayValue = '0';
    _storedValue = null;
    _pendingOperator = null;
    _replaceDisplay = false;
    _errorState = false;
  }

  void clearEntry() {
    if (_errorState) {
      clearAll();
      return;
    }

    _displayValue = '0';
    _replaceDisplay = false;
  }

  void toggleSign() {
    if (_errorState) {
      return;
    }

    final value = _currentValue();
    if (value == 0) {
      _displayValue = '0';
      return;
    }

    _displayValue = _formatValue(-value);
  }

  void applyPercent() {
    if (_errorState) {
      return;
    }

    final value = _currentValue() / 100;
    _displayValue = _formatValue(value);
    _replaceDisplay = true;
  }

  void chooseOperator(String operatorSymbol) {
    if (_errorState) {
      return;
    }

    final currentValue = _currentValue();

    if (_pendingOperator != null && !_replaceDisplay && _storedValue != null) {
      final result = _calculate(_storedValue!, currentValue, _pendingOperator!);
      if (result == null) {
        _setError();
        return;
      }

      _storedValue = result;
      _displayValue = _formatValue(result);
    } else {
      _storedValue = currentValue;
    }

    _pendingOperator = operatorSymbol;
    _replaceDisplay = true;
  }

  void evaluate() {
    if (_errorState || _pendingOperator == null || _storedValue == null) {
      return;
    }

    final result = _calculate(_storedValue!, _currentValue(), _pendingOperator!);
    if (result == null) {
      _setError();
      return;
    }

    _displayValue = _formatValue(result);
    _storedValue = null;
    _pendingOperator = null;
    _replaceDisplay = true;
  }

  double _currentValue() => double.tryParse(_displayValue) ?? 0;

  double? _calculate(double left, double right, String operatorSymbol) {
    switch (operatorSymbol) {
      case '+':
        return left + right;
      case '-':
        return left - right;
      case 'x':
        return left * right;
      case '/':
        if (right == 0) {
          return null;
        }
        return left / right;
      default:
        return right;
    }
  }

  String _formatValue(double value) {
    if (value == 0) {
      return '0';
    }

    final formatted = value.toStringAsFixed(10);
    final trimmed = formatted.replaceFirst(RegExp(r'\.?0+$'), '');
    return trimmed == '-0' ? '0' : trimmed;
  }

  void _resetAfterErrorIfNeeded() {
    if (_errorState) {
      clearAll();
    }
  }

  void _setError() {
    _displayValue = 'Error';
    _storedValue = null;
    _pendingOperator = null;
    _replaceDisplay = true;
    _errorState = true;
  }
}
