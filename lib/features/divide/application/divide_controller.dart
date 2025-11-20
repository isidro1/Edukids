import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/divide_problem.dart';

class DivideController {
  final _rand = Random();
  int score = 0;
  late DivideProblem current;
  bool locked = false;
  bool? lastCorrect;
  VoidCallback? _listener;

  void attachListener(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void init() {
    _generateProblem();
  }

  int _difficultyStep() => (score ~/ 5).clamp(0, 4);
  void _generateProblem() {
    final step = _difficultyStep();
    final maxDivisor = 9 + step * 3; // 9,12,15,18,21
    final maxQuotient = 10 + step * 5; // 10,15,20,25,30
    final divisor = _rand.nextInt(maxDivisor) + 1;
    final quotient = _rand.nextInt(maxQuotient) + 1;
    final dividend = divisor * quotient;
    current = DivideProblem(dividend: dividend, divisor: divisor);
    locked = false;
    lastCorrect = null;
    _notify();
  }

  bool submit(String answerStr) {
    if (locked) return false;
    final parsed = int.tryParse(answerStr);
    if (parsed == null) return false;
    locked = true;
    final correct = parsed == current.result;
    if (correct) score++;
    lastCorrect = correct;
    _notify();
    return correct;
  }

  void next() {
    if (!locked) return;
    _generateProblem();
  }

  void retry() {
    if (!locked) return;
    locked = false;
    lastCorrect = null;
    _notify();
  }
}
