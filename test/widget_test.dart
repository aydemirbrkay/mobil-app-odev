import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:scientific_calculator/main.dart';

Future<void> _setLargeSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1080, 1920));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Text _resultText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('result')));

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(ElevatedButton, label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Renders title and starts at 0', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const ScientificCalculatorApp());

    expect(find.text('Scientific Calculator'), findsOneWidget);
    expect(_resultText(tester).data, '0');
  });

  testWidgets('7 + 8 = 15', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const ScientificCalculatorApp());

    await _press(tester, '7');
    await _press(tester, '+');
    await _press(tester, '8');
    await _press(tester, '=');

    expect(_resultText(tester).data, '15');
  });

  testWidgets('sin(30) treats input as degrees → 0.5',
      (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const ScientificCalculatorApp());

    await _press(tester, 'sin(');
    await _press(tester, '3');
    await _press(tester, '0');
    await _press(tester, ')');
    await _press(tester, '=');

    expect(_resultText(tester).data, '0.5');
  });

  testWidgets('sqrt(9) + 2 ^ 3 = 11', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const ScientificCalculatorApp());

    await _press(tester, 'sqrt(');
    await _press(tester, '9');
    await _press(tester, ')');
    await _press(tester, '+');
    await _press(tester, '2');
    await _press(tester, '^');
    await _press(tester, '3');
    await _press(tester, '=');

    expect(_resultText(tester).data, '11');
  });

  testWidgets('Clear resets the display', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const ScientificCalculatorApp());

    await _press(tester, '5');
    await _press(tester, '+');
    await _press(tester, '5');
    await _press(tester, '=');
    expect(_resultText(tester).data, '10');

    await _press(tester, 'C');
    expect(_resultText(tester).data, '0');
  });
}
