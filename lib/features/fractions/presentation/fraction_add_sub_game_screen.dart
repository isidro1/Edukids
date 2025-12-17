import 'package:flutter/material.dart';
import '../application/fraction_add_sub_controller.dart';
import 'fraction_step_widgets.dart';
import '../../../widgets/numeric_keypad.dart';
import '../../../widgets/animated_feedback.dart';
import '../../../services/audio_service.dart';
import '../../../services/feedback_service.dart';
import '../../../widgets/help_dialog.dart';

// ...existing code similar a fraction_game_screen adaptado...
class FractionAddSubGameScreen extends StatefulWidget {
  const FractionAddSubGameScreen({super.key});
  @override
  State<FractionAddSubGameScreen> createState() =>
      _FractionAddSubGameScreenState();
}

class _FractionAddSubGameScreenState extends State<FractionAddSubGameScreen>
    with SingleTickerProviderStateMixin {
  final controller = FractionAddSubController();
  final audio = AudioService.instance;
  final feedback = FeedbackService.instance;
  late AnimationController _anim;
  String _n = '', _d = '';
  bool enteringNum = true;
  bool? _isCorrect;
  bool _showSug = false;
  bool _stepMode = false;
  int _visibleSteps = 1;
  List<int> _packed = [];
  final ScrollController _scrollCtrl = ScrollController(); // nuevo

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
    _scrollCtrl.dispose(); // nuevo
    super.dispose();
  }

  void _input(String v) {
    audio.play('click');
    if (controller.locked && v != 'del') return;
    setState(() {
      var t = enteringNum ? _n : _d;
      if (v == 'del') {
        if (t.isNotEmpty) t = t.substring(0, t.length - 1);
      } else if (t.length < 3) t += v;
      if (enteringNum)
        _n = t;
      else
        _d = t;
    });
  }

  void _togglePart() => setState(() => enteringNum = !enteringNum);
  void _toggleSteps() {
    setState(() {
      _stepMode = !_stepMode;
      if (_stepMode) {
        controller.refreshSuggestions(); // opcional
        _visibleSteps = 1;
      }
    });
  }

  void _toggleSuggestions() {
    setState(() {
      _showSug = !_showSug;
      if (_showSug) {
        controller.refreshSuggestions();
        _packed = controller.lastSuggestions;
      } else {
        _packed = [];
      }
    });
  }

  void _apply(int pk) {
    final n = pk >> 16;
    final d = pk & 0xFFFF;
    setState(() {
      _n = n.toString();
      _d = d.toString();
    });
  }

  Future<void> _submit() async {
    audio.play('click');
    final res = controller.submit(_n, _d);
    if (res == null) return;
    _isCorrect = res;
    _anim.forward(from: 0);
    if (res) {
      audio.play('correct');
      feedback.success();
      await Future.delayed(const Duration(milliseconds: 450));
      controller.next();
      if (_stepMode) {
        _visibleSteps = 1;
      }
      _n = '';
      _d = '';
      _isCorrect = null;
      _packed = [];
      _showSug = false;
      enteringNum = true; // asegurar empezar en Numerador
      setState(() {});
    } else {
      audio.play('wrong');
      feedback.fail();
      controller.retryClear();
      setState(() {
        _n = '';
        _d = '';
        _isCorrect = null;
        enteringNum = true; // volver al Numerador al reintentar
      });
    }
  }

  Widget _fracBox(String n, String d) => Column(
        children: [
          Container(
            width: 70,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color:
                  enteringNum ? Colors.deepOrange : Colors.deepOrange.shade200,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Text(n,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          Container(
            width: 70,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color:
                  !enteringNum ? Colors.deepOrange : Colors.deepOrange.shade200,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(10)),
            ),
            child: Text(d,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      );

  void _showConfigSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        return StatefulBuilder(builder: (context, modalSetState) {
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
                        controller.updateDifficulty(i);
                        modalSetState(() {});
                        setState(() {});
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            selected ? colors[i] : colors[i].withOpacity(0.35),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(labels[i],
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : Colors.white70)),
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
                  leading:
                      const Icon(Icons.tune_rounded, color: Colors.deepOrange),
                  title: const Text('Configuración'),
                  subtitle: const Text('Selecciona dificultad'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Divider(),
                Align(
                    alignment: Alignment.centerLeft,
                    child: const Text('Dificultad')),
                const SizedBox(height: 8),
                difficultyRow(),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      controller.regenerate();
                      setState(() {
                        _n = '';
                        _d = '';
                        _isCorrect = null;
                        _packed = [];
                        _showSug = false;
                        _visibleSteps = 1;
                        enteringNum = true; // al reiniciar, foco en Numerador
                      });
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reiniciar sesión'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  void _nextStep() {
    setState(() => _visibleSteps++);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fracciones (Suma/Resta)'),
        actions: [
          IconButton(
            icon: Icon(audio.isMuted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => setState(() => audio.setMuted(!audio.isMuted)),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => showDialog(
                context: context,
                builder: (_) => HelpDialog(
                      title: 'Ayuda',
                      instructions: [
                        'Suma y resta fracciones paso a paso.',
                        'Ingresa numerador y denominador.',
                        'Usa pistas para ejemplos.'
                      ],
                    )),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text('Dificultad: ${controller.difficultyLevel + 1}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87)),
                        const SizedBox(width: 12),
                        Row(
                          children: List.generate(
                            (controller.difficultyLevel + 1).clamp(1, 3),
                            (_) => const Icon(Icons.star,
                                size: 16, color: Colors.deepOrange),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.indigo.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.emoji_events,
                                  color: Colors.indigo, size: 16),
                              const SizedBox(width: 6),
                              Text('${controller.score}',
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _showConfigSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  child: const Icon(Icons.tune_rounded, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('¿Cuánto es?',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    Text('Resuelve la operación',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _toggleSteps,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _stepMode ? Colors.teal : Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(_stepMode ? 'Directo' : 'Paso a paso'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _toggleSuggestions,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _showSug ? Colors.orange : Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Pistas'),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _fracBox(p.a.n.toString(), p.a.d.toString()),
                Text(' ${p.opSymbol()} ',
                    style: Theme.of(context).textTheme.headlineSmall),
                _fracBox(p.b.n.toString(), p.b.d.toString()),
                Text(' = ', style: Theme.of(context).textTheme.headlineSmall),
                _fracBox(_n, _d),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _togglePart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(enteringNum ? 'Num' : 'Den',
                      style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (_showSug && _packed.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _packed.map((pk) {
                        final n = pk >> 16;
                        final d = pk & 0xFFFF;
                        final sel = _n == '$n' && _d == '$d';
                        return GestureDetector(
                          onTap: () => _apply(pk),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: sel
                                  ? Colors.orangeAccent.shade100
                                  : Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: sel
                                      ? Colors.orangeAccent
                                      : Colors.orange.shade300,
                                  width: 2),
                            ),
                            child: Text('$n/$d',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange.shade800)),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  if (_stepMode) ...[
                    const SizedBox(height: 18),
                    // SOLO los pasos scrollean; el botón queda fijo abajo de este bloque
                    Flexible(
                      child: SingleChildScrollView(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.only(bottom: 8),
                        child: FractionStepsPanel(
                          steps: controller.explanation,
                          visible: _visibleSteps.clamp(
                            1,
                            controller.explanation.length,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: controller.explanation.isEmpty
                                ? 0
                                : _visibleSteps / controller.explanation.length,
                            minHeight: 8,
                            backgroundColor: Colors.deepOrange.shade100,
                            color: Colors.teal,
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: controller.explanation.isEmpty
                              ? null
                              : (_visibleSteps < controller.explanation.length
                                  ? _nextStep
                                  : null),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            disabledBackgroundColor: Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            controller.explanation.isEmpty
                                ? 'Sin pasos'
                                : (_visibleSteps < controller.explanation.length
                                    ? 'Siguiente paso'
                                    : 'Completado'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            NumericKeypad(onInput: _input, onSubmit: _submit),
            const SizedBox(height: 12),
            AnimatedFeedback(isCorrect: _isCorrect, animationController: _anim),
          ],
        ),
      ),
    );
  }
}
