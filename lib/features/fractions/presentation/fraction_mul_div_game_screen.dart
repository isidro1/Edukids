// ...similar estructura a add_sub, cambiando colores (indigo) y título...
import 'package:flutter/material.dart';
import '../application/fraction_mul_div_controller.dart';
import 'fraction_step_widgets.dart';
import '../../../widgets/numeric_keypad.dart';
import '../../../widgets/animated_feedback.dart';
import '../../../services/audio_service.dart';
import '../../../services/feedback_service.dart';
import '../../../widgets/help_dialog.dart';

class FractionMulDivGameScreen extends StatefulWidget {
  const FractionMulDivGameScreen({super.key});
  @override
  State<FractionMulDivGameScreen> createState() =>
      _FractionMulDivGameScreenState();
}

class _FractionMulDivGameScreenState extends State<FractionMulDivGameScreen>
    with SingleTickerProviderStateMixin {
  final controller = FractionMulDivController();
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
        controller.generateExplanation(); // nuevo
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
        controller.generateExplanation(); // nuevo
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

  // Caja de fracción con foco en Num/Den (indigo)
  Widget _fracBox(String n, String d) => Column(
        children: [
          Container(
            width: 70,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enteringNum ? Colors.indigo : Colors.indigo.shade200,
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
              color: !enteringNum ? Colors.indigo : Colors.indigo.shade200,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(10)),
            ),
            child: Text(d,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      );

  // BottomSheet de configuración (modo y dificultad)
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

          Widget difficultyRow() => Row(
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
                              color: selected ? Colors.white : Colors.white70),
                        ),
                      ),
                    ),
                  );
                }),
              );

          Widget modeRow() => Row(
                children: FractionMulDivMode.values.map((m) {
                  final sel = controller.operationMode == m;
                  final label = m == FractionMulDivMode.mul
                      ? '×'
                      : (m == FractionMulDivMode.div ? '÷' : 'mix');
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton(
                        onPressed: () {
                          controller.updateMode(m);
                          modalSetState(() {});
                          setState(() {});
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: sel
                              ? Colors.indigo
                              : Colors.indigo.withOpacity(0.35),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(label,
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: sel ? Colors.white : Colors.white70)),
                      ),
                    ),
                  );
                }).toList(),
              );

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.tune_rounded, color: Colors.indigo),
                  title: const Text('Configuración'),
                  subtitle: const Text('Modo y dificultad'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Divider(),
                Align(
                    alignment: Alignment.centerLeft,
                    child: const Text('Modo',
                        style: TextStyle(fontWeight: FontWeight.w700))),
                const SizedBox(height: 8),
                modeRow(),
                const SizedBox(height: 12),
                Align(
                    alignment: Alignment.centerLeft,
                    child: const Text('Dificultad',
                        style: TextStyle(fontWeight: FontWeight.w700))),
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
                        enteringNum = true; // foco en Numerador al reiniciar
                      });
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
        });
      },
    );
  }

  // Avanza al siguiente paso y hace auto-scroll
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
        title: const Text('Fracciones (Mul/Div)'),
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
                        'Multiplica o divide fracciones.',
                        'Invierte para dividir.',
                        'Simplifica el resultado.'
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text('Dificultad: ${controller.difficultyLevel + 1}',
                            style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 12),
                        Row(
                          children: List.generate(
                            (controller.difficultyLevel + 1).clamp(1, 3),
                            (_) => const Icon(Icons.star,
                                size: 16, color: Colors.indigo),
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
                    backgroundColor: Colors.indigo,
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
                // Small toggle for numerator/denominator
                ElevatedButton(
                  onPressed: _togglePart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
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
                                width: 2,
                              ),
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
                    // SOLO los pasos scrollean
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
                            backgroundColor: Colors.indigo.shade100,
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
