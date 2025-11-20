import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../subtract/application/subtract_controller.dart';
import 'widgets/subtract_status_bar.dart';
import '../../../widgets/numeric_keypad.dart';
import '../../../widgets/animated_feedback.dart';
import '../../../widgets/help_dialog.dart';
import '../../../services/audio_service.dart';
import '../../../services/feedback_service.dart';

class SubtractGameFeatureScreen extends StatefulWidget {
  const SubtractGameFeatureScreen({super.key});
  @override
  State<SubtractGameFeatureScreen> createState() =>
      _SubtractGameFeatureScreenState();
}

class _SubtractGameFeatureScreenState extends State<SubtractGameFeatureScreen>
    with SingleTickerProviderStateMixin {
  final controller = SubtractController();
  final audio = AudioService.instance;
  final feedback = FeedbackService.instance;
  String _answer = '';
  bool? _isCorrect;
  late AnimationController _anim;
  List<int>? _suggestions;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    controller.attach(() => mounted ? setState(() {}) : null);
    controller.init();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => HelpDialog(
        title: 'Ayuda - Resta',
        instructions: [
          'Observa los números.',
          'Escribe el resultado de la resta.',
          'Pulsa "=" para comprobar.',
          'Completa la sesión para terminar.',
        ],
      ),
    );
  }

  void _input(String v) {
    audio.play('click');
    if (controller.locked && v != 'del') return;
    setState(() {
      if (v == 'del') {
        if (_answer.isNotEmpty) {
          _answer = _answer.substring(0, _answer.length - 1);
        }
      } else if (_answer.length < 3) {
        _answer += v;
      }
    });
  }

  void _changeDifficulty(int level) {
    controller.updateDifficulty(level);
    _answer = '';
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
      _answer = v.toString();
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
            final labels = ['Fácil', 'Normal', 'Difícil'];
            final colors = [Colors.green, Colors.orange, Colors.redAccent];
            Widget difficultyRow() {
              return Row(
                children: List.generate(3, (i) {
                  final selected = controller.difficultyLevel == i;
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
                    leading: const Icon(Icons.tune, color: Colors.redAccent),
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
                        _answer = '';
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

  Future<void> _submit() async {
    audio.play('click');
    final res = controller.submit(_answer);
    if (res == null) return;
    _isCorrect = res;
    feedback.animateForward(_anim);
    if (res) {
      audio.play('correct');
      feedback.success();
      Timer(const Duration(milliseconds: 450), () {
        controller.next();
        _answer = '';
        _isCorrect = null;
        _suggestions = null;
        _showSuggestions = false;
      });
    } else {
      audio.play('wrong');
      feedback.fail();
      setState(() {
        _answer = '';
        controller.retryClear();
        _isCorrect = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resta'),
        actions: [
          IconButton(
            icon: Icon(audio.isMuted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => setState(() => audio.setMuted(!audio.isMuted)),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Configurar',
            onPressed: _showConfigSheet,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Resumen dificultad
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.shade100,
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
                        Text(controller.rewardStars().join(),
                            style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _showConfigSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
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
            SubtractStatusBar(
              solved: controller.solved,
              goal: controller.sessionLength,
              score: controller.score,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('¿Cuánto es?',
                    style: Theme.of(context).textTheme.headlineMedium),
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
                _box(p.a),
                Text(' - ', style: Theme.of(context).textTheme.headlineMedium),
                _box(p.b),
                Text(' = ', style: Theme.of(context).textTheme.headlineMedium),
                _answerBox(_answer),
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
                    final isSelected = _answer == v.toString();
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
            NumericKeypad(onInput: _input, onSubmit: _submit),
            const SizedBox(height: 16),
            AnimatedFeedback(isCorrect: _isCorrect, animationController: _anim),
            const SizedBox(height: 12),
            Text('Puntuación: ${controller.score}',
                style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }

  Widget _box(int n) => Container(
        width: 64,
        height: 64,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text('$n',
            style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
      );

  Widget _answerBox(String txt) => Container(
        width: 80,
        height: 64,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.redAccent, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(txt,
            style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent)),
      );
}
