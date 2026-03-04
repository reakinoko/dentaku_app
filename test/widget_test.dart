import 'package:dentaku_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('calculator performs a simple addition', (tester) async {
    await tester.pumpWidget(const MyApp());

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    await tap('8');
    await tap('+');
    await tap('2');
    await tap('=');

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );

    expect(display.data, '10');
  });
}
