import 'package:dentaku_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('calculator performs a scientific operation', (tester) async {
    await tester.pumpWidget(const MyApp());

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    await tap('9');
    await tap('sqrt');

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );

    expect(display.data, '3');
  });

  testWidgets('AC button switches to C and clears only current entry', (tester) async {
    await tester.pumpWidget(const MyApp());

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    expect(find.text('AC'), findsOneWidget);

    await tap('9');
    expect(find.text('C'), findsOneWidget);

    await tap('C');

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );

    expect(display.data, '0');
    expect(find.text('AC'), findsOneWidget);
  });

  testWidgets('x^y button maps to power operation', (tester) async {
    await tester.pumpWidget(const MyApp());

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    await tap('2');
    await tap('x^y');
    await tap('3');
    await tap('=');

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );

    expect(display.data, '8');
  });

  testWidgets('divide by zero shows error hint and recovers on digit input', (tester) async {
    await tester.pumpWidget(const MyApp());

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    await tap('9');
    await tap('/');
    await tap('0');
    await tap('=');

    expect(find.text('Press a digit or AC to continue'), findsOneWidget);

    await tap('7');
    expect(find.text('Press a digit or AC to continue'), findsNothing);

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '7');
  });
}
