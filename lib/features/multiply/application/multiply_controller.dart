import 'dart:math';
import '../domain/multiply_problem.dart';
import '../domain/multiply_attempt.dart';
import 'package:flutter/foundation.dart';

class MultiplyController {
  static const int baseSessionLength = 10; // antes: sessionLength fijo
  int sessionLength = baseSessionLength; // longitud efectiva según dificultad
  final Random _rand = Random();
  int? selectedTable; // null => aleatoria
  bool randomOrder = true; // true => aleatorio
  int index = 0;
  int score = 0;
  int solved = 0; // nuevo: ejercicios correctos para progreso
  final List<MultiplyProblem> _problems = [];
  final List<MultiplyAttempt> _history = []; // nuevo
  bool locked = false;
  int difficultyLevel = 1; // 0=fácil,1=normal,2=diffícil
  static const _difficultyNames = ['Fácil', 'Normal', 'Difícil'];

  VoidCallback? _listener;
  void attachListener(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void init() {
    _buildSession();
  }

  List<int> lastSuggestions = []; // nuevo: cache de sugerencias

  void updateSettings({int? table, required bool random}) {
    selectedTable = table;
    randomOrder = random;
    _buildSession(); // limpia historial
    lastSuggestions = []; // limpiar
  }

  void updateDifficulty(int level) {
    difficultyLevel = level.clamp(0, 2);
    _buildSession(); // cambio manual: limpia
    lastSuggestions = []; // limpiar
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

  Future<void> _buildSession({bool preserveHistory = false}) async {
    _problems.clear();
    if (!preserveHistory) _history.clear(); // conservar si se pide
    score = preserveHistory ? score : 0;
    solved = preserveHistory ? solved : 0;
    index = 0;
    locked = false;
    lastSuggestions = []; // limpiar sugerencias

    final maxMult = _maxMultiplier();
    if (selectedTable != null) {
      final base = selectedTable!;
      final mults = List<int>.generate(maxMult, (i) => i + 1);
      if (randomOrder) mults.shuffle(_rand);
      sessionLength =
          mults.length < baseSessionLength ? mults.length : baseSessionLength;
      for (final m in mults.take(sessionLength)) {
        _problems.add(MultiplyProblem(a: base, b: m));
      }
    } else {
      // aleatoria
      final seen = <String>{};
      sessionLength = maxMult < baseSessionLength ? maxMult : baseSessionLength;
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
    if (_problems.isEmpty) {
      return const MultiplyProblem(a: 1, b: 1);
    }
    // evitar RangeError si se intenta leer fuera
    final safeIndex = index.clamp(0, _problems.length - 1);
    return _problems[safeIndex];
  }

  bool get finished => index >= _problems.length - 1 && locked;

  void restartSession() {
    _buildSession(); // reinicia y limpia
    lastSuggestions = []; // limpiar
  }

  void increaseDifficulty() {
    if (difficultyLevel < 2) {
      difficultyLevel++;
      _buildSession(preserveHistory: true); // conserva historial
    }
    lastSuggestions = []; // limpiar
  }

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
    }
    _history.add(
      MultiplyAttempt(
        a: current.a,
        b: current.b,
        userAnswer: answer,
        correct: correct,
        difficulty: difficultyName(),
        tableLabel:
            selectedTable == null ? 'Aleatoria' : 'Tabla $selectedTable',
      ),
    );
    if (_history.length > 200) _history.removeAt(0);
    _notify();
    return correct;
  }

  void next() {
    if (!locked) return;
    if (index < _problems.length - 1) {
      index++;
      locked = false;
    }
    lastSuggestions = []; // limpiar en siguiente
    // no avanzar más allá del último
    _notify();
  }

  void retryClear() {
    if (!locked) return;
    locked = false;
    _notify();
  }

  List<MultiplyAttempt> get history => List.unmodifiable(_history); // nuevo

  void refreshSuggestions({int total = 3}) {
    if (_problems.isEmpty) {
      lastSuggestions = [];
      return;
    }
    final correct = current.result;
    final suggestions = <int>{correct};
    final maxSpan = _maxMultiplier() * (selectedTable ?? 10);
    final minVal = max(1, correct - (correct ~/ 2));
    final maxVal = min(maxSpan, correct + (correct ~/ 2) + 2);

    int safety = 0;
    while (suggestions.length < total && safety < 200) {
      safety++;
      final candidate = _rand.nextInt(maxVal - minVal + 1) + minVal;
      if (candidate != correct) suggestions.add(candidate);
    }
    if (suggestions.length < total) {
      // Fallback: agregar números secuenciales
      int extra = 1;
      while (suggestions.length < total) {
        final v = correct + extra;
        suggestions.add(v);
        extra++;
      }
    }
    lastSuggestions = suggestions.toList()..shuffle(_rand);
    _notify(); // opcional si UI escucha
  }

  // El anterior generateSuggestions se sustituye por refreshSuggestions
}
