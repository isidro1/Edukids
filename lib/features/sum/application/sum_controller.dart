import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/sum_problem.dart';

class SumController {
  final _rand = Random();
  int score = 0;
  late SumProblem current;
  bool locked = false;
  bool? lastCorrect;

  VoidCallback? _listener;
  void attachListener(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void init() {
    _generateProblem();
  }

  int _step() => (score ~/ 5).clamp(0, 4);

  void _generateProblem() {
    final step = _step();
    final max = 10 + step * 10; // 10,20,30,40,50
    final a = _rand.nextInt(max) + 1;
    final b = _rand.nextInt(max) + 1;
    current = SumProblem(a: a, b: b);
    locked = false;
    lastCorrect = null;
    _notify();
  }

  bool? submit(String answerStr) {
    if (locked) return null;
    if (answerStr.isEmpty) return null;
    final parsed = int.tryParse(answerStr);
    if (parsed == null) return null;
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

  void retryClear() {
    if (!locked) return;
    locked = false;
    lastCorrect = null;
    _notify();
  }

  int difficultyIndex() => _step(); // para mostrar nivel
}
