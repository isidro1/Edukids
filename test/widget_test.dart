import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:edukids_interactive/main.dart';
import 'package:edukids_interactive/screens/home_screen.dart';
import 'package:edukids_interactive/widgets/numeric_keypad.dart';

void main() {
  testWidgets('HomeScreen displays menu buttons and navigates', (WidgetTester tester) async {
    await tester.pumpWidget(const EduKidsApp());

    expect(find.byType(HomeScreen), findsOneWidget);

    // Check for menu buttons by their labels
    expect(find.text('Suma'), findsOneWidget);
    expect(find.text('Resta'), findsOneWidget);
    expect(find.text('Multiplicación'), findsOneWidget);
    expect(find.text('División'), findsOneWidget);
    expect(find.text('Memoria'), findsOneWidget);
    expect(find.text('Calculadora'), findsOneWidget);
    expect(find.text('Retos Lógicos'), findsOneWidget);

    // Tap on 'Suma' button and verify navigation
    await tester.tap(find.text('Suma'));
    await tester.pumpAndSettle();

    expect(find.text('¿Cuánto es?'), findsOneWidget); // Title on SumScreen
  });

  testWidgets('NumericKeypad onInput callback works correctly', (WidgetTester tester) async {
    String input = '';
    void onInput(String value) {
      input += value;
    }

    bool submitCalled = false;
    void onSubmit() {
      submitCalled = true;
    }

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: NumericKeypad(onInput: onInput, onSubmit: onSubmit),
      ),
    ));

    await tester.tap(find.text('1'));
    await tester.pump();
    expect(input, '1');

    await tester.tap(find.text('5'));
    await tester.pump();
    expect(input, '15');

    await tester.tap(find.text('del'));
    await tester.pump();
    expect(input, '15del'); // Because 'del' is input string, but our keypad sends 'del' string

    // Reset input for clarity
    input = '';
    await tester.tap(find.text('='));
    await tester.pump();
    expect(submitCalled, isTrue);
  });

  testWidgets('SumScreen basic rendering', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: const HomeScreen()));
    await tester.tap(find.text('Suma'));
    await tester.pumpAndSettle();

    expect(find.text('¿Cuánto es?'), findsOneWidget);
    expect(find.byType(NumericKeypad), findsOneWidget);
  });
}
