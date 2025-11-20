import 'package:flutter/foundation.dart';
import '../domain/expression_parser.dart';

class CalculatorController {
  final parser = ExpressionParser();
  String input = '';
  String result = '';
  VoidCallback? _listener;

  void attach(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void clearAll() {
    input = '';
    result = '';
    _notify();
  }

  void appendDigit(String d) {
    input += d;
    _notify();
  }

  void deleteLast() {
    if (input.isNotEmpty) {
      input = input.substring(0, input.length - 1);
      _notify();
    }
  }

  void appendOperator(String op) {
    if (input.isEmpty) return;
    const ops = ['+', '-', '×', '÷'];
    final last = input[input.length - 1];
    if (ops.contains(last)) {
      input = input.substring(0, input.length - 1) + op;
    } else {
      input += op;
    }
    _notify();
  }

  void compute() {
    try {
      final value = parser.evaluate(input);
      result = value.toString();
    } catch (_) {
      result = 'Error';
    }
    _notify();
  }
}
