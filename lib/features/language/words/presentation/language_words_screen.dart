import 'package:flutter/material.dart';
import '../../common/presentation/language_module_scaffold.dart';
import '../../application/language_progress_service.dart';
import '../../../../services/tts_service.dart';

class LanguageWordsScreen extends StatefulWidget {
  const LanguageWordsScreen({super.key});

  @override
  State<LanguageWordsScreen> createState() => _LanguageWordsScreenState();
}

class _LanguageWordsScreenState extends State<LanguageWordsScreen> {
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
      _lifetime = _progress.moduleTotal('words');
      _ready = true;
    });
  }

  Future<void> _handleTap(_WordData data) async {
    await TtsService.instance.speakWord('${data.word}. ${data.description}');
    await _progress.increment('words', data.word);
    setState(() {
      _sessionCompleted.add(data.word);
      _lifetime = _progress.moduleTotal('words');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final progress = 'Escuchadas hoy: ${_sessionCompleted.length} palabras';

    return LanguageModuleScaffold(
      title: 'Palabras básicas',
      subtitle:
          'Observa la palabra y describe la imagen. En próximas versiones escucharás su pronunciación.',
      instructionSpeech:
          'Vamos a escuchar palabras sencillas. Toca cada tarjeta, escucha y repite la frase.',
      progressLabel: progress,
      child: ListView.separated(
        itemCount: _words.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final word = _words[index];
          return LanguageLearningCard(
            title: word.word,
            subtitle: word.description,
            icon: word.icon,
            color: word.color,
            iconSize: 48,
            highlight: _sessionCompleted.contains(word.word),
            onListen: () => _handleTap(word),
            buttonLabel: 'Escuchar',
          );
        },
      ),
    );
  }
}

class _WordData {
  final String word;
  final String description;
  final IconData icon;
  final Color color;

  const _WordData(this.word, this.description, this.icon, this.color);
}

const _words = [
  _WordData('Sol', 'El sol es amarillo.', Icons.wb_sunny, Colors.amber),
  _WordData(
      'Luna', 'La luna brilla de noche.', Icons.nights_stay, Colors.indigo),
  _WordData('Casa', 'Vivimos en una casa.', Icons.house, Colors.green),
  _WordData('Flor', 'Las flores huelen rico.', Icons.local_florist,
      Colors.pinkAccent),
  _WordData('Perro', 'El perro hace “guau”.', Icons.pets, Colors.brown),
  _WordData('Agua', 'El agua es fresca.', Icons.water, Colors.blueAccent),
];
