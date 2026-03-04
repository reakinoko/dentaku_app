import 'package:flutter/material.dart';

import 'calculator_engine.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '電卓アプリ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE07A2D)),
        scaffoldBackgroundColor: const Color(0xFFF8F1E7),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final CalculatorEngine _engine = CalculatorEngine();

  static const List<List<_CalculatorButtonData>> _buttonRows = [
    [
      _CalculatorButtonData('AC', _ButtonRole.function),
      _CalculatorButtonData('+/-', _ButtonRole.function),
      _CalculatorButtonData('%', _ButtonRole.function),
      _CalculatorButtonData('pi', _ButtonRole.science),
      _CalculatorButtonData('e', _ButtonRole.science),
    ],
    [
      _CalculatorButtonData('sin', _ButtonRole.science),
      _CalculatorButtonData('cos', _ButtonRole.science),
      _CalculatorButtonData('tan', _ButtonRole.science),
      _CalculatorButtonData('log', _ButtonRole.science),
      _CalculatorButtonData('ln', _ButtonRole.science),
    ],
    [
      _CalculatorButtonData('sqrt', _ButtonRole.science),
      _CalculatorButtonData('x^2', _ButtonRole.science),
      _CalculatorButtonData('1/x', _ButtonRole.science),
      _CalculatorButtonData('x^y', _ButtonRole.operator),
      _CalculatorButtonData('/', _ButtonRole.operator),
    ],
    [
      _CalculatorButtonData('7', _ButtonRole.digit),
      _CalculatorButtonData('8', _ButtonRole.digit),
      _CalculatorButtonData('9', _ButtonRole.digit),
      _CalculatorButtonData('x', _ButtonRole.operator),
      _CalculatorButtonData('-', _ButtonRole.operator),
    ],
    [
      _CalculatorButtonData('4', _ButtonRole.digit),
      _CalculatorButtonData('5', _ButtonRole.digit),
      _CalculatorButtonData('6', _ButtonRole.digit),
      _CalculatorButtonData('+', _ButtonRole.operator),
      _CalculatorButtonData('=', _ButtonRole.primary),
    ],
    [
      _CalculatorButtonData('1', _ButtonRole.digit),
      _CalculatorButtonData('2', _ButtonRole.digit),
      _CalculatorButtonData('3', _ButtonRole.digit),
      _CalculatorButtonData('0', _ButtonRole.digit),
      _CalculatorButtonData('.', _ButtonRole.digit),
    ],
  ];

  void _handleButtonPress(String label) {
    setState(() {
      if (RegExp(r'^\d$').hasMatch(label)) {
        _engine.inputDigit(label);
        return;
      }

      switch (label) {
        case '.':
          _engine.inputDecimal();
          break;
        case 'AC':
          _engine.clearAll();
          break;
        case '+/-':
          _engine.toggleSign();
          break;
        case '%':
          _engine.applyPercent();
          break;
        case 'pi':
        case 'e':
          _engine.inputConstant(label);
          break;
        case 'sin':
        case 'cos':
        case 'tan':
        case 'log':
        case 'ln':
        case 'sqrt':
        case 'x^2':
        case '1/x':
          _engine.applyUnary(label);
          break;
        case '+':
        case '-':
        case 'x':
        case '/':
          _engine.chooseOperator(label);
          break;
        case 'x^y':
          _engine.chooseOperator('^');
          break;
        case '=':
          _engine.evaluate();
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8F1E7), Color(0xFFF2D4B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _CalculatorDisplay(engine: _engine),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Column(
                        children: [
                          for (var rowIndex = 0;
                              rowIndex < _buttonRows.length;
                              rowIndex++) ...[
                            if (rowIndex > 0) const SizedBox(height: 12),
                            Expanded(
                              child: Row(
                                children: [
                                  for (var buttonIndex = 0;
                                      buttonIndex <
                                          _buttonRows[rowIndex].length;
                                      buttonIndex++) ...[
                                    if (buttonIndex > 0)
                                      const SizedBox(width: 12),
                                    Expanded(
                                      child: _CalculatorButton(
                                        data: _buttonRows[rowIndex][buttonIndex],
                                        onPressed: () => _handleButtonPress(
                                          _buttonRows[rowIndex][buttonIndex]
                                              .label,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalculatorDisplay extends StatelessWidget {
  const _CalculatorDisplay({required this.engine});

  final CalculatorEngine engine;

  @override
  Widget build(BuildContext context) {
    final pendingLabel = switch (engine.pendingOperator) {
      '^' => 'x^y',
      final op => op,
    };

    final statusText = pendingLabel == null
        ? 'DEG fixed'
        : 'DEG fixed  |  pending: $pendingLabel';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2433),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '電卓アプリ',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFFF4C18A),
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C3448),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Scientific',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFFD7DEE9),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            statusText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFD7DEE9),
                ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                engine.displayValue,
                key: const ValueKey('calculator_display'),
                maxLines: 1,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color:
                          engine.isError ? const Color(0xFFFFB4A9) : Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.data,
    required this.onPressed,
  });

  final _CalculatorButtonData data;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, foregroundColor) = switch (data.role) {
      _ButtonRole.digit => (Colors.white, const Color(0xFF1E2433)),
      _ButtonRole.function => (const Color(0xFFF2E4D5), const Color(0xFF6C4A2C)),
      _ButtonRole.science => (const Color(0xFFDCE6F7), const Color(0xFF23406A)),
      _ButtonRole.operator => (const Color(0xFFE07A2D), Colors.white),
      _ButtonRole.primary => (const Color(0xFFB6541A), Colors.white),
    };

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: EdgeInsets.zero,
        textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(data.label),
        ),
      ),
    );
  }
}

class _CalculatorButtonData {
  const _CalculatorButtonData(this.label, this.role);

  final String label;
  final _ButtonRole role;
}

enum _ButtonRole {
  digit,
  function,
  science,
  operator,
  primary,
}
