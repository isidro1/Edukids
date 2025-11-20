import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/sum_problem.dart';

class SumController {
  static const int baseSessionLength = 10;
  int sessionLength = baseSessionLength;

  final _rand = Random();
  int difficultyLevel = 1; // 0=fácil,1=normal,2=difícil
  static const _difficultyNames = ['Fácil', 'Normal', 'Difícil'];

  int score = 0;
  int solved = 0;
  late SumProblem current;
  bool locked = false;
  bool? lastCorrect;

  List<int> lastSuggestions = []; // nuevo
  VoidCallback? _listener;
  void attachListener(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void init() {
    _generateProblem();
  }

  String difficultyName() => _difficultyNames[difficultyLevel];
  List<String> rewardStars() => List.generate(difficultyLevel + 1, (_) => '⭐');

  int _maxOperand() {
    switch (difficultyLevel) {
      case 0:
        return 10;
      case 2:
        return 50;
      default:
        return 20;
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
    _generateProblem();
  }

  bool get finished => solved >= sessionLength;

  void _generateProblem() {
    final max = _maxOperand();
    final a = _rand.nextInt(max) + 1;
    final b = _rand.nextInt(max) + 1;
    current = SumProblem(a: a, b: b);
    locked = false;
    lastCorrect = null;
    _notify();
  }

  bool? submit(String answerStr) {
    if (locked || finished) return null;
    if (answerStr.isEmpty) return null;
    final parsed = int.tryParse(answerStr);
    if (parsed == null) return null;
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
    if (finished) return;
    lastSuggestions = [];
    _generateProblem();
  }

  void retryClear() {
    if (!locked) return;
    locked = false;
    lastCorrect = null;
    _notify();
  }

  void refreshSuggestions({int total = 3}) {
    lastSuggestions = [];
    final correct = current.result;
    final set = <int>{correct};
    final span = _maxOperand() * 2;
    final minVal = max(1, correct - (correct ~/ 2));
    final maxVal = min(span, correct + (correct ~/ 2) + 2);
    int guard = 0;
    while (set.length < total && guard < 200) {
      guard++;
      final v = _rand.nextInt(maxVal - minVal + 1) + minVal;
      if (v != correct) set.add(v);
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
