import 'package:flutter/material.dart';
import '../../common/presentation/language_module_scaffold.dart';
import '../../application/language_progress_service.dart';
import '../../../../services/tts_service.dart';

class LanguageVowelsScreen extends StatefulWidget {
  const LanguageVowelsScreen({super.key});

  @override
  State<LanguageVowelsScreen> createState() => _LanguageVowelsScreenState();
}

class _LanguageVowelsScreenState extends State<LanguageVowelsScreen> {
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
      _lifetime = _progress.moduleTotal('vowels');
      _ready = true;
    });
  }

  Future<void> _handleTap(_VowelData data) async {
    await TtsService.instance.speakWord(data.speech);
    await _progress.increment('vowels', data.id);
    setState(() {
      _sessionCompleted.add(data.id);
      _lifetime = _progress.moduleTotal('vowels');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final progress =
        'Has escuchado ${_sessionCompleted.length} de ${_vowels.length} vocales';

    return LanguageModuleScaffold(
      title: 'Aprender vocales',
      subtitle:
          'Repite en voz alta cada vocal. Muy pronto escucharás el sonido.',
      instructionSpeech:
          'Vamos a jugar con las vocales. Toca cada tarjeta y repite conmigo: a, e, i, o, u.',
      progressLabel: progress,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
        children: _vowels
            .map(
              (v) => LanguageLearningCard(
                title: v.title,
                subtitle: v.subtitle,
                icon: v.icon,
                color: v.color,
                highlight: _sessionCompleted.contains(v.id),
                onListen: () => _handleTap(v),
                buttonLabel: 'Escuchar ${v.title}',
              ),
            )
            .toList(),
      ),
    );
  }
}

class _VowelData {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String speech;

  const _VowelData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.speech,
  });
}

const _vowels = [
  _VowelData(
    id: 'A',
    title: 'A',
    subtitle: 'Como "agua"',
    icon: Icons.water_drop,
    color: Colors.redAccent,
    speech: 'Letra A, como agua.',
  ),
  _VowelData(
    id: 'E',
    title: 'E',
    subtitle: 'Como "elefante"',
    icon: Icons.emoji_nature,
    color: Colors.orange,
    speech: 'Letra E, como elefante.',
  ),
  _VowelData(
    id: 'I',
    title: 'I',
    subtitle: 'Como "iguana"',
    icon: Icons.pets,
    color: Colors.pinkAccent,
    speech: 'Letra I, como iguana.',
  ),
  _VowelData(
    id: 'O',
    title: 'O',
    subtitle: 'Como "oso"',
    icon: Icons.filter_hdr,
    color: Colors.blueAccent,
    speech: 'Letra O, como oso.',
  ),
  _VowelData(
    id: 'U',
    title: 'U',
    subtitle: 'Como "uva"',
    icon: Icons.grass,
    color: Colors.green,
    speech: 'Letra U, como uva.',
  ),
];
