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
  static const int sessionLength = 10;
  int solved = 0;
  int difficultyLevel = 1; // 0=fácil,1=normal,2=difícil
  static const _difficultyNames = ['Fácil', 'Normal', 'Difícil'];
  List<int> lastSuggestions = [];

  void attachListener(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void init() {
    _generateProblem();
  }

  int _difficultyStep() => (score ~/ 5).clamp(0, 4);
  void _generateProblem() {
    final maxD = _maxDividend();
    // rangos por dificultad (switch clásico)
    int divisorMax;
    switch (difficultyLevel) {
      case 0:
        divisorMax = 5;
        break;
      case 2:
        divisorMax = 12;
        break;
      default:
        divisorMax = 9;
    }
    int multiplierMax;
    switch (difficultyLevel) {
      case 0:
        multiplierMax = 8;
        break;
      case 2:
        multiplierMax = 15;
        break;
      default:
        multiplierMax = 12;
    }

    int divisor = _rand.nextInt(divisorMax - 2) + 2; // 2..divisorMax
    int multiplier;
    int dividend;
    int guard = 0;
    do {
      guard++;
      multiplier = _rand.nextInt(multiplierMax - 2) + 2; // 2..multiplierMax
      dividend = divisor * multiplier;
      if (guard > 200) break;
    } while (dividend > maxD);

    current = DivideProblem(dividend: dividend, divisor: divisor);
    locked = false;
    lastCorrect = null;
    lastSuggestions = [];
    _notify();
  }

  bool submit(String answerStr) {
    if (locked) return false;
    final parsed = int.tryParse(answerStr);
    if (parsed == null) return false;
    locked = true;
    final correct = parsed == current.result;
    if (correct) {
      score++;
      solved++;
    }
    lastCorrect = correct;
    _notify();
    return correct;
  }

  void next() {
    if (!locked) return;
    if (finished()) return;
    _generateProblem();
  }

  void retry() {
    if (!locked) return;
    locked = false;
    lastCorrect = null;
    _notify();
  }

  bool finished() => solved >= sessionLength;

  String difficultyName() => _difficultyNames[difficultyLevel];
  List<String> rewardStars() => List.generate(difficultyLevel + 1, (_) => '⭐');

  int _maxDividend() {
    switch (difficultyLevel) {
      case 0:
        return 30; // Fácil (más pequeño)
      case 2:
        return 150; // Difícil
      default:
        return 80; // Normal
    }
  }

  void updateDifficulty(int level) {
    difficultyLevel = level.clamp(0, 2);
    restartSession();
  }

  void restartSession() {
    score = 0;
    solved = 0;
    locked = false;
    lastCorrect = null;
    lastSuggestions = [];
    _generateProblem(); // asumiendo método existente
  }

  void refreshSuggestions({int total = 3}) {
    lastSuggestions = [];
    final correct = current.result;
    final set = <int>{correct};
    final minVal = correct > 2 ? correct - 2 : 1;
    final maxVal = correct + 3;
    int guard = 0;
    while (set.length < total && guard < 100) {
      guard++;
      final v = _rand.nextInt(maxVal - minVal + 1) + minVal;
      if (v != correct && v > 0) set.add(v);
    }
    if (set.length < total) {
      int extra = 1;
      while (set.length < total) {
        set.add(correct + extra);
        extra++;
      }
    }
    lastSuggestions = set.toList()..shuffle(_rand);
    _notify();
  }
}
