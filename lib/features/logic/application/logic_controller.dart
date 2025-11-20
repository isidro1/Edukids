import 'package:flutter/foundation.dart';
import '../domain/logic_puzzle.dart';

class LogicController {
  final List<LogicPuzzle> _all = [
    const LogicPuzzle(
      question: '¿Qué número sigue?\n2,4,6,8, ?',
      options: ['9', '10', '12', '14'],
      correctIndex: 1,
    ),
    const LogicPuzzle(
      question: 'Patrón: ▲, ■, ▲, ■, ?',
      options: ['▲', '●', '■', '◆'],
      correctIndex: 0,
    ),
    const LogicPuzzle(
      question: 'Si hoy es lunes, dentro de 3 días será:',
      options: ['Miércoles', 'Jueves', 'Viernes', 'Martes'],
      correctIndex: 1,
    ),
    const LogicPuzzle(
      question: 'Falta: ⬛, ⬛, ◯, ◯, ⬛, ⬛, ?',
      options: ['◯', '⬛', '△', '☆'],
      correctIndex: 0,
    ),
  ];

  int index = 0;
  int score = 0;
  bool locked = false;
  bool? lastCorrect;
  VoidCallback? _listener;
  int? selectedIndex; // nuevo

  void attach(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  LogicPuzzle get current => _all[index];
  int get total => _all.length;

  void select(int option) {
    if (locked) return;
    locked = true;
    selectedIndex = option; // nuevo
    final correct = option == current.correctIndex;
    if (correct) score++;
    lastCorrect = correct;
    _notify();
  }

  void next() {
    if (!locked) return;
    if (index < _all.length - 1) {
      index++;
      locked = false;
      lastCorrect = null;
      selectedIndex = null; // limpiar
      _notify();
    }
  }

  bool finished() => index >= _all.length - 1 && locked;
  void reset() {
    index = 0;
    score = 0;
    locked = false;
    lastCorrect = null;
    selectedIndex = null; // limpiar
    _notify();
  }
}
