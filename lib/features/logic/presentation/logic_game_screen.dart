import 'package:flutter/material.dart';
import '../../logic/application/logic_controller.dart';
import '../../../widgets/help_dialog.dart';
import '../../../services/audio_service.dart';
import '../../../services/feedback_service.dart';

class LogicGameFeatureScreen extends StatefulWidget {
  const LogicGameFeatureScreen({super.key});
  @override
  State<LogicGameFeatureScreen> createState() => _LogicGameFeatureScreenState();
}

class _LogicGameFeatureScreenState extends State<LogicGameFeatureScreen> {
  final controller = LogicController();
  final audio = AudioService.instance;
  final feedback = FeedbackService.instance;

  @override
  void initState() {
    super.initState();
    controller.attach(() => mounted ? setState(() {}) : null);
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => HelpDialog(
        title: 'Ayuda - Retos Lógicos',
        instructions: [
          'Lee la pregunta.',
          'Pulsa la opción correcta.',
          'Avanza hasta terminar.',
          'Reinicia para volver a practicar.',
        ],
      ),
    );
  }

  void _select(int i) {
    if (controller.locked) return;
    audio.play('click');
    controller.select(i);
    if (controller.lastCorrect == true) {
      audio.play('correct');
      feedback.success();
    } else {
      audio.play('wrong');
      feedback.fail();
    }
  }

  void _next() {
    audio.play('click');
    controller.next();
  }

  void _restart() {
    audio.play('click');
    controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Retos Lógicos'),
        actions: [
          IconButton(
            icon: Icon(audio.isMuted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => setState(() => audio.setMuted(!audio.isMuted)),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Pregunta ${controller.index + 1} de ${controller.total}',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            Text(
              p.question,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ...List.generate(p.options.length, (i) {
              final opt = p.options[i];
              final bool locked = controller.locked;
              final bool isCorrect = i == p.correctIndex;
              final bool isSelectedWrong =
                  locked && controller.selectedIndex == i && !isCorrect;
              Color base;
              if (!locked) {
                base = Colors.orangeAccent;
              } else if (isCorrect) {
                base = Colors.green;
              } else if (isSelectedWrong) {
                base = Colors.redAccent;
              } else {
                base = Colors.orangeAccent.withOpacity(0.5);
              }
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ElevatedButton(
                  onPressed: () => _select(i),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: base,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(opt, style: const TextStyle(fontSize: 20)),
                ),
              );
            }),
            const Spacer(),
            if (controller.locked && !controller.finished())
              ElevatedButton(
                onPressed: _next,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Siguiente',
                    style: TextStyle(fontSize: 20, color: Colors.white)),
              )
            else if (controller.finished())
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _restart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 20),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Reiniciar',
                        style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: 16),
                  Text('Puntuación: ${controller.score}',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
