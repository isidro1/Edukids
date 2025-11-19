import 'dart:math';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../widgets/numeric_keypad.dart';
import '../widgets/animated_feedback.dart';
import '../widgets/help_dialog.dart';

class SumScreen extends StatefulWidget {
  const SumScreen({super.key});

  @override
  State<SumScreen> createState() => _SumScreenState();
}

class _SumScreenState extends State<SumScreen>
    with SingleTickerProviderStateMixin {
  final Random _random = Random();
  late int _num1;
  late int _num2;
  String _userAnswer = '';
  int _score = 0;
  bool? _isCorrect;
  late AnimationController _feedbackController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _muted = false;
  bool _inputLocked = false;
  bool _missingAssetsNotified =
      false; // notifica una sola vez si faltan sonidos

  @override
  void initState() {
    super.initState();
    _generateProblem();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _generateProblem() {
    // dificultad progresiva basada en la puntuación
    final int step = (_score ~/ 5).clamp(0, 4);
    final int max = 10 + step * 10; // 10, 20, 30, 40, 50
    setState(() {
      _num1 = _random.nextInt(max) + 1;
      _num2 = _random.nextInt(max) + 1;
      _userAnswer = '';
      _isCorrect = null;
    });
  }

  Future<void> _playSfx(String name) async {
    if (_muted) return;
    try {
      String? ext;
      // Verifica si existe mp3 o wav
      for (final candidate in ['mp3', 'wav']) {
        try {
          await rootBundle.load('assets/sounds/$name.$candidate');
          ext = candidate;
          break;
        } catch (_) {
          // sigue probando
        }
      }

      if (ext != null) {
        await _audioPlayer.play(AssetSource('sounds/$name.$ext'));
      } else {
        if (!_missingAssetsNotified && mounted) {
          _missingAssetsNotified = true;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No se encontraron assets para correct/wrong (mp3 o wav) en assets/sounds/.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (!_missingAssetsNotified && mounted) {
        _missingAssetsNotified = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Error al reproducir sonido. Verifica assets/sounds/ y pubspec.yaml.',
            ),
          ),
        );
      }
    }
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

  void _handleInput(String value) {
    // click en cualquier tecla del keypad
    _playClickSound();
    // Permite borrar incluso si está bloqueado
    if (_inputLocked && value != 'del') return;
    setState(() {
      if (value == 'del') {
        if (_userAnswer.isNotEmpty) {
          _userAnswer = _userAnswer.substring(0, _userAnswer.length - 1);
        }
      } else {
        if (_userAnswer.length < 3) {
          _userAnswer += value;
        }
      }
    });
  }

  Future<void> _checkAnswer() async {
    // click para tecla "="
    await _playClickSound();
    if (_inputLocked) return;
    if (_userAnswer.isEmpty) return;
    final int? answer = int.tryParse(_userAnswer);
    if (answer == null) return;

    setState(() => _inputLocked = true);

    final bool correct = answer == _num1 + _num2;

    setState(() {
      _isCorrect = correct;
      if (correct) {
        _score++;
      }
    });

    _feedbackController.forward(from: 0);

    if (correct) {
      _playSfx('correct'); // usar helper con fallback
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(seconds: 1));
      _generateProblem();
      setState(() => _inputLocked = false);
    } else {
      _playSfx('wrong'); // usar helper con fallback
      HapticFeedback.lightImpact();
      // Limpiar la respuesta y permitir reintento inmediato
      setState(() {
        _userAnswer = '';
        _inputLocked = false;
      });
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(
        title: 'Ayuda - Juego de Suma',
        instructions: [
          'Observa los dos números que aparecen en pantalla.',
          'Usa el teclado numérico para ingresar la suma de ambos números.',
          'Pulsa el botón "=" para verificar tu respuesta.',
          'Si la respuesta es correcta, ganarás un punto y se mostrará un nuevo problema.',
          'Si es incorrecta, intenta de nuevo con otro número.',
          '¡Diviértete aprendiendo a sumar!',
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suma'),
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
              '¿Cuánto es?',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildNumberBox(_num1),
                Text(
                  ' + ',
                  style: theme.textTheme.headlineMedium,
                ),
                _buildNumberBox(_num2),
                Text(
                  ' = ',
                  style: theme.textTheme.headlineMedium,
                ),
                _buildAnswerBox(_userAnswer),
              ],
            ),
            const SizedBox(height: 24),
            NumericKeypad(
              onInput: (value) {
                _handleInput(value);
              },
              onSubmit: _checkAnswer,
            ),
            const SizedBox(height: 24),
            AnimatedFeedback(
              isCorrect: _isCorrect,
              animationController: _feedbackController,
            ),
            const Spacer(),
            Text(
              'Puntuación: $_score',
              style: theme.textTheme.headlineMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberBox(int number) {
    return Container(
      width: 70,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.orangeAccent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: const TextStyle(
            fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildAnswerBox(String answer) {
    return Container(
      width: 100,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orangeAccent, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        answer,
        style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.orangeAccent),
      ),
    );
  }
}
