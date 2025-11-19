import 'dart:math';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../widgets/numeric_keypad.dart';
import '../widgets/animated_feedback.dart';
import '../widgets/help_dialog.dart';

class DivideScreen extends StatefulWidget {
  const DivideScreen({super.key});

  @override
  State<DivideScreen> createState() => _DivideScreenState();
}

class _DivideScreenState extends State<DivideScreen>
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
  bool _missingAssetsNotified = false;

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
    setState(() {
      // dificultad progresiva: aumenta rangos con la puntuación
      final step = (_score ~/ 5).clamp(0, 4); // cada 5 puntos
      final maxDivisor = 9 + step * 3; // 9,12,15,18,21
      final maxQuotient = 10 + step * 5; // 10,15,20,25,30
      _num2 = _random.nextInt(maxDivisor) + 1; // evita 0
      final quotient = _random.nextInt(maxQuotient) + 1;
      _num1 = _num2 * quotient; // resultado entero
      _userAnswer = '';
      _isCorrect = null;
      _inputLocked = false;
    });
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

  void _handleInput(String value) {
    // click en cualquier tecla del keypad
    _playClickSound();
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

    final bool correct = answer == _num1 ~/ _num2;

    setState(() {
      _isCorrect = correct;
      if (correct) {
        _score++;
      }
    });

    _feedbackController.forward(from: 0);

    if (correct) {
      _playSfx('correct');
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(seconds: 1), _generateProblem);
    } else {
      _playSfx('wrong');
      HapticFeedback.lightImpact();
      // Limpiar y permitir reintento inmediato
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
        title: 'Ayuda - Juego de División',
        instructions: [
          'Observa los dos números que aparecen en pantalla.',
          'El primer número es el dividendo, el segundo el divisor.',
          'Usa el teclado numérico para ingresar el resultado entero de la división.',
          'Pulsa el botón "=" para verificar tu respuesta.',
          'Si la respuesta es correcta, ganarás un punto y se mostrará un nuevo problema.',
          'Si es incorrecta, intenta de nuevo con otro número.',
          '¡Diviértete aprendiendo a dividir!',
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('División'),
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
                  ' ÷ ',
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
        color: Colors.blueAccent,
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
        border: Border.all(color: Colors.blueAccent, width: 2),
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
            color: Colors.blueAccent),
      ),
    );
  }
}
