import 'dart:math';
import '../domain/multiply_problem.dart';
import 'package:flutter/foundation.dart';

class MultiplyController {
  static const int sessionLength = 10;

  final Random _rand = Random();
  int? selectedTable; // null => aleatoria
  bool randomOrder = true; // true => aleatorio
  int index = 0;
  int score = 0;
  int solved = 0;
  final List<MultiplyProblem> _problems = [];
  final List<String> history = [];
  bool locked = false;
  int difficultyLevel = 1; // 0=fácil,1=normal,2=diffícil
  static const _difficultyNames = ['Fácil', 'Normal', 'Difícil'];

  VoidCallback? _listener;
  void attachListener(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void init() {
    _buildSession();
  }

  void updateSettings({int? table, required bool random}) {
    selectedTable = table;
    randomOrder = random;
    _buildSession();
  }

  void updateDifficulty(int level) {
    difficultyLevel = level.clamp(0, 2);
    _buildSession(); // regenera los problemas
  }

  String difficultyName() => _difficultyNames[difficultyLevel];

  int _maxMultiplier() {
    switch (difficultyLevel) {
      case 0:
        return 5; // Fácil
      case 2:
        return 12; // Difícil
      default:
        return 10; // Normal
    }
  }

  List<String> rewardStars() {
    return List<String>.generate(difficultyLevel + 1, (_) => '⭐');
  }

  void _buildSession() {
    _problems.clear();
    history.clear();
    score = 0;
    solved = 0;
    index = 0;
    locked = false;

    final maxMult = _maxMultiplier();
    if (selectedTable != null) {
      final base = selectedTable!;
      final mults = List<int>.generate(maxMult, (i) => i + 1);
      if (randomOrder) mults.shuffle(_rand);
      for (final m in mults.take(sessionLength)) {
        _problems.add(MultiplyProblem(a: base, b: m));
      }
    } else {
      final seen = <String>{};
      while (_problems.length < sessionLength) {
        final a = _rand.nextInt(10) + 1;
        final b = _rand.nextInt(maxMult) + 1;
        final key = '$a-$b';
        if (seen.add(key)) {
          _problems.add(MultiplyProblem(a: a, b: b));
        }
      }
      if (!randomOrder) {
        _problems.sort((p1, p2) {
          final c = p1.a.compareTo(p2.a);
          return c != 0 ? c : p1.b.compareTo(p2.b);
        });
      }
    }
    _notify();
  }

  MultiplyProblem get current {
    if (_problems.isEmpty) return const MultiplyProblem(a: 1, b: 1);
    return _problems[index];
  }

  bool get finished => index >= _problems.length;

  /// Devuelve true si correcto, false si incorrecto, null si finalizado.
  bool? submit(String answerStr) {
    if (locked || finished) return null;
    if (answerStr.isEmpty) return null;
    final answer = int.tryParse(answerStr);
    if (answer == null) return null;
    final correct = answer == current.result;
    locked = true;
    if (correct) {
      score++;
      solved++;
      history.add('${current.a} × ${current.b} = $answer');
      if (history.length > 10) history.removeAt(0);
    }
    _notify();
    return correct;
  }

  void next() {
    if (!locked) return;
    if (finished) return;
    index++;
    locked = false;
    _notify();
  }

  void retryClear() {
    if (!locked) return;
    locked = false;
    _notify();
  }
}
