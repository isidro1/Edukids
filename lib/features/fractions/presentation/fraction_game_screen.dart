import 'package:flutter/material.dart';
import '../../fractions/application/fraction_controller.dart';
import '../../../widgets/animated_feedback.dart';
import '../../../widgets/numeric_keypad.dart'; // se puede reutilizar solo para numerador, luego para denominador
import '../../../services/audio_service.dart';
import '../../../services/feedback_service.dart';
import '../../../widgets/help_dialog.dart';
import 'fraction_step_widgets.dart'; // nuevo

class FractionGameFeatureScreen extends StatefulWidget {
  const FractionGameFeatureScreen({super.key});
  @override
  State<FractionGameFeatureScreen> createState() =>
      _FractionGameFeatureScreenState();
}

class _FractionGameFeatureScreenState extends State<FractionGameFeatureScreen>
    with SingleTickerProviderStateMixin {
  final controller = FractionController();
  final audio = AudioService.instance;
  final feedback = FeedbackService.instance;

  late AnimationController _anim;
  String _numAns = '';
  String _denAns = '';
  bool enteringNumerator = true;
  bool? _isCorrect;
  bool _showSuggestions = false;
  bool _stepMode = false; // nuevo
  List<int> _suggestionsPacked = [];
  int _visibleSteps = 1; // nuevo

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

  void _input(String v) {
    audio.play('click');
    if (controller.locked && v != 'del') return;
    setState(() {
      String target = enteringNumerator ? _numAns : _denAns;
      if (v == 'del') {
        if (target.isNotEmpty) {
          target = target.substring(0, target.length - 1);
        }
      } else if (target.length < 3) {
        target += v;
      }
      if (enteringNumerator) {
        _numAns = target;
      } else {
        _denAns = target;
      }
    });
  }

  void _togglePart() {
    setState(() => enteringNumerator = !enteringNumerator);
  }

  void _toggleSuggestions() {
    setState(() {
      _showSuggestions = !_showSuggestions;
      if (_showSuggestions) {
        controller.refreshSuggestions();
        _suggestionsPacked = controller.lastSuggestions;
      } else {
        _suggestionsPacked = [];
      }
    });
  }

  void _applySuggestion(int packed) {
    final n = packed >> 16;
    final d = packed & 0xFFFF;
    setState(() {
      _numAns = n.toString();
      _denAns = d.toString();
    });
  }

  void _toggleStepMode() {
    setState(() {
      _stepMode = !_stepMode;
      if (_stepMode) {
        controller.generateExplanation();
        _visibleSteps = 1;
      }
    });
  }

  Future<void> _submit() async {
    audio.play('click');
    final res = controller.submit(_numAns, _denAns);
    if (res == null) return;
    _isCorrect = res;
    _anim.forward(from: 0);
    if (res) {
      audio.play('correct');
      feedback.success();
      await Future.delayed(const Duration(milliseconds: 450));
      controller.next();
      if (_stepMode) {
        controller.generateExplanation();
        _visibleSteps = 1;
      }
      _numAns = '';
      _denAns = '';
      _isCorrect = null;
      _suggestionsPacked = [];
      _showSuggestions = false;
      setState(() {});
    } else {
      audio.play('wrong');
      feedback.fail();
      controller.retryClear();
      setState(() {
        _isCorrect = null;
        _numAns = '';
        _denAns = '';
      });
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => HelpDialog(
        title: 'Ayuda - Fracciones',
        instructions: [
          'Ingresa numerador y denominador.',
          'Cambia entre ellos con el botón superior.',
          'Usa pistas si necesitas ayuda.',
          'Completa la sesión para avanzar.',
        ],
      ),
    );
  }

  Widget _fractionBox(String num, String den) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enteringNumerator
                ? Colors.orangeAccent
                : Colors.orange.shade200,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Text(num,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
        ),
        Container(
          width: 72,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: !enteringNumerator
                ? Colors.orangeAccent
                : Colors.orange.shade200,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(12)),
          ),
          child: Text(den,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.current;
    final r = p.result();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fracciones'),
        actions: [
          IconButton(
              icon: Icon(audio.isMuted ? Icons.volume_off : Icons.volume_up),
              onPressed: () => setState(() => audio.setMuted(!audio.isMuted))),
          IconButton(
              icon: const Icon(Icons.help_outline), onPressed: _showHelp),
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
                        Text('Dificultad: ${controller.difficultyLevel + 1}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 12),
                        Text(controller.score.toString()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _togglePart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  child: Text(enteringNumerator ? 'Numerador' : 'Denominador',
                      style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('¿Cuánto es?',
                    style: Theme.of(context).textTheme.headlineMedium),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _toggleStepMode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _stepMode ? Colors.teal : Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                      icon: Icon(
                        _stepMode ? Icons.menu_book : Icons.menu_book_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                      label: Text(_stepMode ? 'Directo' : 'Paso a paso',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _toggleSuggestions,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _showSuggestions
                            ? Colors.orange
                            : Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                      icon: Icon(
                          _showSuggestions
                              ? Icons.lightbulb
                              : Icons.lightbulb_outline,
                          color: Colors.white,
                          size: 20),
                      label: Text(_showSuggestions ? 'Ocultar' : 'Pistas',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _fractionBox(p.a.n.toString(), p.a.d.toString()),
                Text(' ${p.opSymbol()} ',
                    style: Theme.of(context).textTheme.headlineMedium),
                _fractionBox(p.b.n.toString(), p.b.d.toString()),
                Text(' = ', style: Theme.of(context).textTheme.headlineMedium),
                _fractionBox(_numAns, _denAns),
              ],
            ),
            if (_showSuggestions && _suggestionsPacked.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _suggestionsPacked.map((pk) {
                  final n = pk >> 16;
                  final d = pk & 0xFFFF;
                  final selected =
                      _numAns == n.toString() && _denAns == d.toString();
                  return GestureDetector(
                    onTap: () => _applySuggestion(pk),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.orangeAccent.shade100
                            : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? Colors.orangeAccent
                              : Colors.orange.shade300,
                          width: 2,
                        ),
                      ),
                      child: Text('$n/$d',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade800)),
                    ),
                  );
                }).toList(),
              ),
            ],
            if (_stepMode) ...[
              const SizedBox(height: 20),
              FractionStepsPanel(
                steps: controller.explanation,
                visible: _visibleSteps.clamp(1, controller.explanation.length),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: _visibleSteps / controller.explanation.length,
                      backgroundColor: Colors.orange.shade100,
                      color: Colors.teal,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _visibleSteps < controller.explanation.length
                        ? () => setState(() => _visibleSteps++)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      disabledBackgroundColor: Colors.grey.shade400,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    child: Text(
                      _visibleSteps < controller.explanation.length
                          ? 'Siguiente paso'
                          : 'Completado',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            NumericKeypad(onInput: _input, onSubmit: _submit),
            const SizedBox(height: 16),
            AnimatedFeedback(isCorrect: _isCorrect, animationController: _anim),
            const SizedBox(height: 12),
            Text('Resultado simplificado: ${r.n}/${r.d}',
                style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
