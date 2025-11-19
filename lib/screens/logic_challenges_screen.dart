import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../widgets/help_dialog.dart';

class LogicChallengesScreen extends StatefulWidget {
  const LogicChallengesScreen({super.key});

  @override
  State<LogicChallengesScreen> createState() => _LogicChallengesScreenState();
}

class _LogicChallengesScreenState extends State<LogicChallengesScreen> {
  final List<_LogicPuzzle> _puzzles = [
    _LogicPuzzle(
      question: '¿Qué número sigue en la secuencia?\n2, 4, 6, 8, ?',
      options: ['9', '10', '12', '14'],
      correctIndex: 1,
    ),
    _LogicPuzzle(
      question: '¿Cuál patrón completa la serie?\n▲, ■, ▲, ■, ?',
      options: ['▲', '●', '■', '◆'],
      correctIndex: 0,
    ),
    _LogicPuzzle(
      question: 'Si hoy es lunes, ¿qué día será dentro de 3 días?',
      options: ['Miércoles', 'Jueves', 'Viernes', 'Martes'],
      correctIndex: 1,
    ),
    _LogicPuzzle(
      question: '¿Cuál figura falta?\n⬛, ⬛, ◯, ◯, ⬛, ⬛, ?',
      options: ['◯', '⬛', '△', '☆'],
      correctIndex: 0,
    ),
  ];

  int _currentPuzzleIndex = 0;
  int? _selectedOptionIndex;
  bool? _isCorrect;
  int _score = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _muted = false; // botón silencio
  bool _missingAssetsNotified = false;

  void _playSound(String asset) async {
    if (_muted) return;
    await _audioPlayer.play(AssetSource(asset));
  }

  Future<void> _playSfx(String name) async {
    if (_muted) return;
    try {
      String? ext;
      for (final e in ['mp3', 'wav']) {
        try {
          await rootBundle.load('assets/sounds/$name.$e');
          ext = e;
          break;
        } catch (_) {}
      }
      if (ext != null) {
        await _audioPlayer.play(AssetSource('sounds/$name.$ext'));
      } else if (!_missingAssetsNotified && mounted) {
        _missingAssetsNotified = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'No se encontraron sonidos (mp3 o wav) en assets/sounds/.')),
        );
      }
    } catch (_) {}
  }

  Future<void> _playClickSound() async {
    if (_muted) return;
    try {
      String? ext;
      for (final e in ['mp3', 'wav']) {
        try {
          await rootBundle.load('assets/sounds/click.$e');
          ext = e;
          break;
        } catch (_) {}
      }
      if (ext != null) {
        await _audioPlayer.play(AssetSource('sounds/click.$ext'));
      } else if (!_missingAssetsNotified && mounted) {
        _missingAssetsNotified = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('No se encontró click.(mp3|wav) en assets/sounds/.')),
        );
      }
    } catch (_) {}
  }

  void _selectOption(int index) {
    _playClickSound(); // sonido de click al seleccionar
    if (_selectedOptionIndex != null) return; // prevent re-selection
    final correct = index == _puzzles[_currentPuzzleIndex].correctIndex;
    setState(() {
      _selectedOptionIndex = index;
      _isCorrect = correct;
      if (correct) {
        _score++;
        _playSfx('correct');
      } else {
        _playSfx('wrong');
      }
    });
    if (correct) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _nextPuzzle() {
    setState(() {
      _selectedOptionIndex = null;
      _isCorrect = null;
      if (_currentPuzzleIndex < _puzzles.length - 1) {
        _currentPuzzleIndex++;
      } else {
        _showFinalScore();
      }
    });
  }

  void _showFinalScore() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¡Has terminado!'),
        content: Text('Tu puntuación es $_score de ${_puzzles.length}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _restart();
            },
            child: const Text('Jugar de nuevo'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Volver'),
          ),
        ],
      ),
    );
  }

  void _restart() {
    setState(() {
      _currentPuzzleIndex = 0;
      _selectedOptionIndex = null;
      _isCorrect = null;
      _score = 0;
    });
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(
        title: 'Ayuda - Retos Lógicos',
        instructions: [
          'Lee cuidadosamente cada pregunta o patrón.',
          'Selecciona la opción que creas correcta.',
          'Recibirás retroalimentación inmediata.',
          'Al finalizar, verás tu puntuación total.',
          'Estos retos ayudan a entrenar tu pensamiento lógico.',
          '¡Disfruta y aprende!',
        ],
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = _puzzles[_currentPuzzleIndex];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Retos Lógicos'),
        actions: [
          IconButton(
            icon: Icon(
                _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
            tooltip: _muted ? 'Activar sonido' : 'Silenciar',
            onPressed: () => setState(() => _muted = !_muted),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'Ayuda',
            onPressed: _showHelp,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Pregunta ${_currentPuzzleIndex + 1} de ${_puzzles.length}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Text(
              puzzle.question,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ...List.generate(
              puzzle.options.length,
              (index) {
                final option = puzzle.options[index];
                Color? optionColor;
                if (_selectedOptionIndex != null) {
                  if (index == _selectedOptionIndex) {
                    optionColor =
                        _isCorrect == true ? Colors.green : Colors.redAccent;
                  } else if (index == puzzle.correctIndex) {
                    optionColor = Colors.green;
                  }
                }
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ElevatedButton(
                    onPressed: () => _selectOption(index),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: optionColor ?? Colors.orangeAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      option,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            if (_selectedOptionIndex != null)
              ElevatedButton(
                onPressed: _nextPuzzle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Siguiente',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LogicPuzzle {
  final String question;
  final List<String> options;
  final int correctIndex;

  _LogicPuzzle({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}
