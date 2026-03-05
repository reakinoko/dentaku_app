import 'dart:math' as math;

class CalculatorEngine {
  static const Set<String> _supportedOperators = {'+', '-', 'x', '/', '^'};

  String _displayValue = '0';
  double? _storedValue;
  String? _pendingOperator;
  bool _replaceDisplay = false;
  bool _errorState = false;

  String get displayValue => _displayValue;
  bool get isError => _errorState;
  String? get pendingOperator => _pendingOperator;
  bool get shouldShowAllClear =>
      _displayValue == '0' &&
      _storedValue == null &&
      _pendingOperator == null &&
      !_errorState;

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

  void inputConstant(String constant) {
    _resetAfterErrorIfNeeded();

    switch (constant) {
      case 'pi':
        _displayValue = _formatValue(math.pi);
        break;
      case 'e':
        _displayValue = _formatValue(math.e);
        break;
      default:
        return;
    }

    _replaceDisplay = true;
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

    final currentValue = _currentValue();
    final value = switch (_pendingOperator) {
      '+' || '-' when _storedValue != null => _storedValue! * currentValue / 100,
      'x' || '/' || '^' => currentValue / 100,
      null => currentValue / 100,
      _ => currentValue / 100,
    };

    _displayValue = _formatValue(value);
    _replaceDisplay = true;
  }

  void applyUnary(String function) {
    if (_errorState) {
      return;
    }

    final input = _currentValue();
    final double? result = switch (function) {
      'sin' => _applyTrig(math.sin, input),
      'cos' => _applyTrig(math.cos, input),
      'tan' => _applyTan(input),
      'log' => input <= 0 ? null : math.log(input) / math.ln10,
      'ln' => input <= 0 ? null : math.log(input),
      'sqrt' => input < 0 ? null : math.sqrt(input),
      'x^2' => input * input,
      '1/x' => input == 0 ? null : 1 / input,
      _ => null,
    };

    if (result == null) {
      _setError();
      return;
    }

    if (result.isNaN || !result.isFinite) {
      _setError();
      return;
    }

    _displayValue = _formatValue(result);
    _replaceDisplay = true;
  }

  void chooseOperator(String operatorSymbol) {
    if (_errorState) {
      return;
    }

    if (!_supportedOperators.contains(operatorSymbol)) {
      _setError();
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
    final double? result = switch (operatorSymbol) {
      '+' => left + right,
      '-' => left - right,
      'x' => left * right,
      '/' => right == 0 ? null : left / right,
      '^' => math.pow(left, right).toDouble(),
      _ => null,
    };

    if (result == null) {
      return null;
    }

    if (result.isNaN || !result.isFinite) {
      return null;
    }

    return result;
  }

  double _applyTrig(double Function(double) operation, double degrees) {
    final radians = degrees * math.pi / 180;
    return operation(radians);
  }

  double? _applyTan(double degrees) {
    final radians = degrees * math.pi / 180;
    final cosine = math.cos(radians);
    if (cosine.abs() < 1e-10) {
      return null;
    }

    return math.tan(radians);
  }

  String _formatValue(double value) {
    final normalized = _normalizeValue(value);
    if (normalized == 0) {
      return '0';
    }

    final magnitude = normalized.abs();
    if (magnitude >= 1000000000000 || magnitude < 0.000000001) {
      return normalized.toStringAsPrecision(10);
    }

    final formatted = normalized.toStringAsFixed(10);
    return formatted.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  double _normalizeValue(double value) {
    if (value.abs() < 1e-10) {
      return 0;
    }

    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 1e-10) {
      return rounded;
    }

    return value;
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
