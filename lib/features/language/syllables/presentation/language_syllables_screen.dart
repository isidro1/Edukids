import 'package:flutter/material.dart';
import '../../common/presentation/language_module_scaffold.dart';
import '../../application/language_progress_service.dart';
import '../../../../services/tts_service.dart';

class LanguageSyllablesScreen extends StatefulWidget {
  const LanguageSyllablesScreen({super.key});

  @override
  State<LanguageSyllablesScreen> createState() =>
      _LanguageSyllablesScreenState();
}

class _LanguageSyllablesScreenState extends State<LanguageSyllablesScreen> {
  final _progress = LanguageProgressService.instance;
  final Set<String> _sessionCompleted = {};
  int _lifetime = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _progress.ensureReady();
    setState(() {
      _lifetime = _progress.moduleTotal('syllables');
      _ready = true;
    });
  }

  Future<void> _handleTap(_SyllableData data) async {
    await TtsService.instance.speakWord('${data.syllable}. ${data.example}.');
    await _progress.increment('syllables', data.syllable);
    setState(() {
      _sessionCompleted.add(data.syllable);
      _lifetime = _progress.moduleTotal('syllables');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final progress = 'Has practicado ${_sessionCompleted.length} sílabas';

    return LanguageModuleScaffold(
      title: 'Pronunciar sílabas',
      subtitle:
          'Lee cada sílaba y combina con la palabra sugerida. Muy pronto podrás escuchar su sonido.',
      instructionSpeech:
          'Escucha las sílabas y repite conmigo. Después di la palabra completa, por ejemplo: ma, mamá.',
      progressLabel: progress,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
        children: _syllables
            .map(
              (s) => LanguageLearningCard(
                title: s.syllable,
                subtitle: 'Ejemplo: ${s.example}',
                icon: s.icon,
                color: s.color,
                highlight: _sessionCompleted.contains(s.syllable),
                onListen: () => _handleTap(s),
                buttonLabel: s.syllable,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _SyllableData {
  final String syllable;
  final String example;
  final IconData icon;
  final Color color;

  const _SyllableData(this.syllable, this.example, this.icon, this.color);
}

const _syllables = [
  _SyllableData('MA', 'mamá', Icons.family_restroom, Colors.blueAccent),
  _SyllableData('PA', 'papá', Icons.male, Colors.cyan),
  _SyllableData('LA', 'lava', Icons.auto_fix_high, Colors.deepPurple),
  _SyllableData('PE', 'pelo', Icons.face, Colors.orange),
  _SyllableData('TA', 'taza', Icons.coffee, Colors.green),
  _SyllableData('LU', 'luna', Icons.brightness_2, Colors.indigo),
];
