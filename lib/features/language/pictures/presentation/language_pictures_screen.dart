import 'package:flutter/material.dart';
import '../../common/presentation/language_module_scaffold.dart';
import '../../application/language_progress_service.dart';
import '../../../../services/tts_service.dart';

class LanguagePicturesScreen extends StatefulWidget {
  const LanguagePicturesScreen({super.key});

  @override
  State<LanguagePicturesScreen> createState() => _LanguagePicturesScreenState();
}

class _LanguagePicturesScreenState extends State<LanguagePicturesScreen> {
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
      _lifetime = _progress.moduleTotal('pictures');
      _ready = true;
    });
  }

  Future<void> _handleTap(_PictureData data) async {
    await TtsService.instance.speakWord('${data.word}. ${data.description}');
    await _progress.increment('pictures', data.word);
    setState(() {
      _sessionCompleted.add(data.word);
      _lifetime = _progress.moduleTotal('pictures');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final progress = 'Imágenes escuchadas hoy: ${_sessionCompleted.length}';

    return LanguageModuleScaffold(
      title: 'Imágenes y palabras',
      subtitle:
          'Relaciona la imagen con su palabra. Pronto añadiremos audio en español e inglés.',
      instructionSpeech:
          'Observa cada dibujo, escucha cómo se dice y repite fuerte la palabra.',
      progressLabel: progress,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
        children: _items
            .map(
              (item) => LanguageLearningCard(
                title: item.word,
                subtitle: item.description,
                icon: item.icon,
                color: item.color,
                highlight: _sessionCompleted.contains(item.word),
                onListen: () => _handleTap(item),
                buttonLabel: 'Escuchar',
                iconSize: 60,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _PictureData {
  final String word;
  final String description;
  final IconData icon;
  final Color color;

  const _PictureData(this.word, this.description, this.icon, this.color);
}

const _items = [
  _PictureData('Manzana', 'Roja y dulce.', Icons.apple, Colors.redAccent),
  _PictureData(
      'Carro', 'Se usa para viajar.', Icons.directions_car, Colors.blue),
  _PictureData(
      'Pelota', 'Para jugar y botar.', Icons.sports_basketball, Colors.orange),
  _PictureData('Libro', 'Para leer cuentos.', Icons.menu_book, Colors.purple),
  _PictureData('Pez', 'Vive en el agua.', Icons.set_meal, Colors.teal),
  _PictureData('Árbol', 'Da sombra y oxígeno.', Icons.park, Colors.green),
  _PictureData('Gato', 'Dice miau.', Icons.pets, Colors.indigo),
  _PictureData('Helado', 'Frío y dulce.', Icons.icecream, Colors.pinkAccent),
  _PictureData('Avión', 'Vuela en el cielo.', Icons.flight, Colors.lightBlue),
  _PictureData('Zapato', 'Protege tus pies.', Icons.checkroom, Colors.brown),
  _PictureData('Reloj', 'Marca la hora.', Icons.watch, Colors.deepPurple),
  _PictureData(
      'Camión', 'Lleva muchas cosas.', Icons.local_shipping, Colors.deepOrange),
];
