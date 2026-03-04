import 'package:dentaku_app/calculator_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculatorEngine', () {
    test('adds two numbers', () {
      final engine = CalculatorEngine();

      engine.inputDigit('1');
      engine.inputDigit('2');
      engine.chooseOperator('+');
      engine.inputDigit('7');
      engine.evaluate();

      expect(engine.displayValue, '19');
    });

    test('supports decimal and percent conversion', () {
      final engine = CalculatorEngine();

      engine.inputDigit('5');
      engine.inputDigit('0');
      engine.applyPercent();

      expect(engine.displayValue, '0.5');
    });

    test('shows recoverable error on divide by zero', () {
      final engine = CalculatorEngine();

      engine.inputDigit('9');
      engine.chooseOperator('/');
      engine.inputDigit('0');
      engine.evaluate();

      expect(engine.displayValue, 'Error');

      engine.inputDigit('7');

      expect(engine.displayValue, '7');
    });

    test('toggles sign on the current value', () {
      final engine = CalculatorEngine();

      engine.inputDigit('8');
      engine.toggleSign();

      expect(engine.displayValue, '-8');
    });
  });
}
