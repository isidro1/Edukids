import 'package:flutter/material.dart';
import '../../common/presentation/language_module_scaffold.dart';
import '../../application/language_progress_service.dart';
import '../../../../services/tts_service.dart';

class LanguageLettersScreen extends StatefulWidget {
  const LanguageLettersScreen({super.key});

  @override
  State<LanguageLettersScreen> createState() => _LanguageLettersScreenState();
}

class _LanguageLettersScreenState extends State<LanguageLettersScreen> {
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
      _lifetime = _progress.moduleTotal('letters');
      _ready = true;
    });
  }

  Future<void> _handleTap(_LetterData data) async {
    await TtsService.instance.speakWord('Letra ${data.upper}');
    await _progress.increment('letters', data.upper);
    setState(() {
      _sessionCompleted.add(data.upper);
      _lifetime = _progress.moduleTotal('letters');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final progress = 'Hoy has escuchado ${_sessionCompleted.length} letras';

    return LanguageModuleScaffold(
      title: 'Aprender letras',
      subtitle:
          'Observa la letra grande y pequeña. Muy pronto podrás escuchar cómo suena cada una.',
      instructionSpeech:
          'Vamos a conocer letras mayúsculas y minúsculas. Toca una tarjeta y repite el nombre de la letra.',
      progressLabel: progress,
      child: GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.7,
        children: _letters
            .map(
              (l) => LanguageLearningCard(
                title: l.upper,
                subtitle: 'minúscula: ${l.lower}',
                color: l.color,
                icon: null,
                highlight: _sessionCompleted.contains(l.upper),
                onListen: () => _handleTap(l),
                buttonLabel: 'Escuchar',
                titleStyle: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
                subtitleStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
                showButton: false,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _LetterData {
  final String upper;
  final String lower;
  final Color color;

  const _LetterData(this.upper, this.lower, this.color);
}

const _palette = [
  Colors.redAccent,
  Colors.deepOrange,
  Colors.amber,
  Colors.green,
  Colors.teal,
  Colors.blue,
  Colors.deepPurple,
  Colors.pinkAccent,
];

final List<_LetterData> _letters = [
  const _LetterData('A', 'a', Colors.redAccent),
  const _LetterData('B', 'b', Colors.deepOrange),
  const _LetterData('C', 'c', Colors.amber),
  const _LetterData('D', 'd', Colors.green),
  const _LetterData('E', 'e', Colors.teal),
  const _LetterData('F', 'f', Colors.blue),
  const _LetterData('G', 'g', Colors.deepPurple),
  const _LetterData('H', 'h', Colors.pinkAccent),
  _LetterData('I', 'i', _palette[0]),
  _LetterData('J', 'j', _palette[1]),
  _LetterData('K', 'k', _palette[2]),
  _LetterData('L', 'l', _palette[3]),
  _LetterData('M', 'm', _palette[4]),
  _LetterData('N', 'n', _palette[5]),
  _LetterData('Ñ', 'ñ', _palette[6]),
  _LetterData('O', 'o', _palette[7]),
  _LetterData('P', 'p', _palette[0]),
  _LetterData('Q', 'q', _palette[1]),
  _LetterData('R', 'r', _palette[2]),
  _LetterData('S', 's', _palette[3]),
  _LetterData('T', 't', _palette[4]),
  _LetterData('U', 'u', _palette[5]),
  _LetterData('V', 'v', _palette[6]),
  _LetterData('W', 'w', _palette[7]),
  _LetterData('X', 'x', _palette[0]),
  _LetterData('Y', 'y', _palette[1]),
  _LetterData('Z', 'z', _palette[2]),
];
