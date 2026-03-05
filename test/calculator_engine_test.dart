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

    test('applies sine in degree mode', () {
      final engine = CalculatorEngine();

      engine.inputDigit('3');
      engine.inputDigit('0');
      engine.applyUnary('sin');

      expect(double.parse(engine.displayValue), closeTo(0.5, 0.0000000001));
    });

    test('supports power operation', () {
      final engine = CalculatorEngine();

      engine.inputDigit('2');
      engine.chooseOperator('^');
      engine.inputDigit('3');
      engine.evaluate();

      expect(engine.displayValue, '8');
    });

    test('supports decimal input and ignores repeated decimal point', () {
      final engine = CalculatorEngine();

      engine.inputDigit('1');
      engine.inputDecimal();
      engine.inputDecimal();
      engine.inputDigit('5');

      expect(engine.displayValue, '1.5');
    });

    test('toggles sign', () {
      final engine = CalculatorEngine();

      engine.inputDigit('8');
      engine.toggleSign();

      expect(engine.displayValue, '-8');
    });

    test('supports logarithm functions', () {
      final engine = CalculatorEngine();

      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.inputDigit('0');
      engine.applyUnary('log');

      expect(engine.displayValue, '2');

      engine.inputConstant('e');
      engine.applyUnary('ln');

      expect(engine.displayValue, '1');
    });

    test('supports reciprocal', () {
      final engine = CalculatorEngine();

      engine.inputDigit('4');
      engine.applyUnary('1/x');

      expect(engine.displayValue, '0.25');
    });

    test('applies percent in binary context for addition', () {
      final engine = CalculatorEngine();

      engine.inputDigit('2');
      engine.inputDigit('0');
      engine.inputDigit('0');
      engine.chooseOperator('+');
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.applyPercent();
      engine.evaluate();

      expect(engine.displayValue, '220');
    });

    test('supports constants', () {
      final engine = CalculatorEngine();

      engine.inputConstant('pi');

      expect(double.parse(engine.displayValue), closeTo(3.1415926536, 0.000000001));
    });

    test('clears current entry while keeping pending operator', () {
      final engine = CalculatorEngine();

      engine.inputDigit('1');
      engine.inputDigit('2');
      engine.chooseOperator('+');
      engine.inputDigit('3');
      engine.inputDigit('4');
      engine.clearEntry();
      engine.inputDigit('5');
      engine.evaluate();

      expect(engine.displayValue, '17');
    });

    test('shows error for undefined tangent input', () {
      final engine = CalculatorEngine();

      engine.inputDigit('9');
      engine.inputDigit('0');
      engine.applyUnary('tan');

      expect(engine.displayValue, 'Error');
    });

    test('replaces pending operator before next operand', () {
      final engine = CalculatorEngine();

      engine.inputDigit('5');
      engine.chooseOperator('+');
      engine.chooseOperator('-');
      engine.inputDigit('2');
      engine.evaluate();

      expect(engine.displayValue, '3');
    });

    test('shows error for unknown operator', () {
      final engine = CalculatorEngine();

      engine.inputDigit('9');
      engine.chooseOperator('?');

      expect(engine.displayValue, 'Error');
    });

    test('shows recoverable error on invalid domain input', () {
      final engine = CalculatorEngine();

      engine.inputDigit('9');
      engine.toggleSign();
      engine.applyUnary('sqrt');

      expect(engine.displayValue, 'Error');

      engine.inputDigit('7');

      expect(engine.displayValue, '7');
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
  });
}
