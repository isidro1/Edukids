import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../application/sum_controller.dart';
import 'widgets/sum_status_bar.dart';
import '../../../widgets/numeric_keypad.dart';
import '../../../widgets/animated_feedback.dart';
import '../../../widgets/help_dialog.dart';
import '../../../services/audio_service.dart';
import '../../../services/feedback_service.dart';

class SumGameFeatureScreen extends StatefulWidget {
  const SumGameFeatureScreen({super.key});
  @override
  State<SumGameFeatureScreen> createState() => _SumGameFeatureScreenState();
}

class _SumGameFeatureScreenState extends State<SumGameFeatureScreen>
    with SingleTickerProviderStateMixin {
  final controller = SumController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final audio = AudioService.instance;
  final feedback = FeedbackService.instance;
  bool _muted = false;
  bool _missingAssetsNotified = false;
  String _userAnswer = '';
  bool? _isCorrect;
  late AnimationController _feedbackController;
  List<int>? _suggestions;
  bool _showSuggestions = false;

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
    audio.play('click');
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

  void _changeDifficulty(int level) {
    controller.updateDifficulty(level);
    _userAnswer = '';
    _isCorrect = null;
    _suggestions = null;
    _showSuggestions = false;
    setState(() {});
  }

  void _toggleSuggestions() {
    setState(() {
      _showSuggestions = !_showSuggestions;
      if (_showSuggestions) {
        controller.refreshSuggestions();
        _suggestions = controller.lastSuggestions;
      } else {
        _suggestions = null;
      }
    });
  }

  void _applySuggestion(int v) {
    setState(() {
      _userAnswer = v.toString();
    });
  }

  void _showConfigSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        final theme = Theme.of(context);
        return StatefulBuilder(
          builder: (context, modalSetState) {
            Widget difficultyRow() {
              final labels = ['Fácil', 'Normal', 'Difícil'];
              return Row(
                children: List.generate(3, (i) {
                  final selected = controller.difficultyLevel == i;
                  final colors = [
                    Colors.green,
                    Colors.orange,
                    Colors.redAccent
                  ];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton(
                        onPressed: () {
                          _changeDifficulty(i);
                          modalSetState(() {});
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: selected
                              ? colors[i]
                              : colors[i].withOpacity(0.35),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.tune, color: Colors.orange),
                    title: Text('Configuración',
                        style: theme.textTheme.titleMedium),
                    subtitle: const Text('Selecciona dificultad'),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Divider(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child:
                        Text('Dificultad', style: theme.textTheme.titleSmall),
                  ),
                  const SizedBox(height: 8),
                  difficultyRow(),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        controller.restartSession();
                        _userAnswer = '';
                        _isCorrect = null;
                        _suggestions = null;
                        _showSuggestions = false;
                        setState(() {});
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reiniciar sesión'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _checkAnswer() async {
    audio.play('click');
    final res = controller.submit(_userAnswer);
    if (res == null) return;
    _isCorrect = res;
    _feedbackController.forward(from: 0);
    if (res) {
      audio.play('correct');
      feedback.success();
      await Future.delayed(const Duration(milliseconds: 450));
      controller.next();
      _userAnswer = '';
      _isCorrect = null;
      _suggestions = null;
      _showSuggestions = false;
    } else {
      audio.play('wrong');
      feedback.fail();
      controller.retryClear();
      setState(() {
        _userAnswer = '';
        _isCorrect = null;
      });
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => HelpDialog(
        title: 'Ayuda - Suma',
        instructions: [
          'Observa los dos números.',
          'Ingresa la suma y pulsa "=".',
          'La dificultad aumenta cada 5 puntos.',
          'Puedes borrar con la tecla de borrado.',
          'Practica y mejora tu puntaje.',
        ],
      ),
    );
  }

  Widget _numberBox(int n) {
    return Container(
      width: 70,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.orangeAccent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
        ],
      ),
      alignment: Alignment.center,
      child: Text('$n',
          style: const TextStyle(
              fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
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
        border: Border.all(color: Colors.orangeAccent, width: 2),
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
            color: Colors.orangeAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prob = controller.current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suma'),
        actions: [
          IconButton(
            icon: Icon(audio.isMuted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => setState(() => audio.setMuted(!audio.isMuted)),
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
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Dificultad: ${controller.difficultyName()}',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          controller.rewardStars().join(),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _showConfigSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  child: const Icon(Icons.tune_rounded, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SumStatusBar(
              score: controller.score,
              difficulty: controller.difficultyLevel,
              solved: controller.solved,
              goal: controller.sessionLength,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('¿Cuánto es?', style: theme.textTheme.headlineMedium),
                ElevatedButton.icon(
                  onPressed: _toggleSuggestions,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _showSuggestions ? Colors.orange : Colors.grey.shade600,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: Icon(
                    _showSuggestions
                        ? Icons.lightbulb
                        : Icons.lightbulb_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: Text(
                    _showSuggestions ? 'Ocultar' : 'Pistas',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _numberBox(prob.a),
                Text(' + ', style: theme.textTheme.headlineMedium),
                _numberBox(prob.b),
                Text(' = ', style: theme.textTheme.headlineMedium),
                _answerBox(_userAnswer),
              ],
            ),
            if (_showSuggestions && _suggestions != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _suggestions!.map(
                  (v) {
                    final isSelected = _userAnswer == v.toString();
                    return GestureDetector(
                      onTap: () => _applySuggestion(v),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.orangeAccent.shade100
                              : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? Colors.orangeAccent
                                : Colors.orange.shade300,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          v.toString(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ),
                    );
                  },
                ).toList(),
              ),
            ],
            const SizedBox(height: 24),
            NumericKeypad(
              onInput: _handleInput,
              onSubmit: _checkAnswer,
            ),
            const SizedBox(height: 16),
            AnimatedFeedback(
              isCorrect: _isCorrect,
              animationController: _feedbackController,
            ),
            const SizedBox(height: 12),
            Text('Puntuación: ${controller.score}',
                style: theme.textTheme.headlineMedium),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
