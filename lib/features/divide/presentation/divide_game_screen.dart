import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../application/divide_controller.dart';
import 'widgets/divide_status_bar.dart';
import '../../../widgets/numeric_keypad.dart';
import '../../../widgets/animated_feedback.dart';
import '../../../widgets/help_dialog.dart';

class DivideGameFeatureScreen extends StatefulWidget {
  const DivideGameFeatureScreen({super.key});
  @override
  State<DivideGameFeatureScreen> createState() =>
      _DivideGameFeatureScreenState();
}

class _DivideGameFeatureScreenState extends State<DivideGameFeatureScreen>
    with SingleTickerProviderStateMixin {
  final controller = DivideController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _muted = false;
  bool _missingAssetsNotified = false;
  String _userAnswer = '';
  late AnimationController _feedbackController;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    controller.attachListener(() {
      if (mounted) setState(() {});
    });
    controller.init();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playClick() async {
    if (_muted) return;
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/click.$e');
        await _audioPlayer.play(AssetSource('sounds/click.$e'));
        return;
      } catch (_) {}
    }
    if (!_missingAssetsNotified && mounted) {
      _missingAssetsNotified = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontró click.(mp3|wav)')),
      );
    }
  }

  Future<void> _playSfx(String name) async {
    if (_muted) return;
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/$name.$e');
        await _audioPlayer.play(AssetSource('sounds/$name.$e'));
        return;
      } catch (_) {}
    }
  }

  void _handleInput(String value) {
    _playClick();
    if (controller.locked && value != 'del') return;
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
    await _playClick();
    if (_userAnswer.isEmpty) return;
    final correct = controller.submit(_userAnswer);
    _isCorrect = correct;
    _feedbackController.forward(from: 0);
    if (correct) {
      _playSfx('correct');
      HapticFeedback.mediumImpact();
      Timer(const Duration(seconds: 1), () {
        controller.next();
        _userAnswer = '';
        _isCorrect = null;
      });
    } else {
      _playSfx('wrong');
      HapticFeedback.lightImpact();
      setState(() {
        _userAnswer = '';
        controller.retry();
        _isCorrect = null;
      });
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => HelpDialog(
        title: 'Ayuda - División',
        instructions: [
          'Observa los números (dividendo ÷ divisor).',
          'Ingresa el resultado entero y confirma con "=".',
          'La dificultad aumenta con tu puntuación (cada 5 puntos).',
          'Si fallas puedes intentar de nuevo sin perder tu marcador.',
          '¡Aprende y practica división!',
        ],
      ),
    );
  }

  Widget _box(int number) {
    return Container(
      width: 70,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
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

  Widget _answerBox(String answer) {
    return Container(
      width: 100,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueAccent, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2))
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prob = controller.current;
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
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Nuevo problema',
            onPressed: () {
              controller
                  .next(); // si estaba bloqueado avanza, si no genera de nuevo
              _userAnswer = '';
              _isCorrect = null;
              setState(() {});
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DivideStatusBar(
              score: controller.score,
              step: controller.score ~/ 5,
            ),
            const SizedBox(height: 24),
            Text('¿Cuánto es?', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _box(prob.dividend),
                Text(' ÷ ', style: theme.textTheme.headlineMedium),
                _box(prob.divisor),
                Text(' = ', style: theme.textTheme.headlineMedium),
                _answerBox(_userAnswer),
              ],
            ),
            const SizedBox(height: 24),
            NumericKeypad(
              onInput: _handleInput,
              onSubmit: _checkAnswer,
            ),
            const SizedBox(height: 24),
            AnimatedFeedback(
              isCorrect: _isCorrect,
              animationController: _feedbackController,
            ),
            const Spacer(),
            Text('Puntuación: ${controller.score}',
                style: theme.textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
