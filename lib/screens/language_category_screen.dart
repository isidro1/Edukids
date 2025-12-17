import 'package:flutter/material.dart';
import '../widgets/module_menu.dart';
import '../widgets/module_tile.dart';
import '../features/language/vowels/presentation/language_vowels_screen.dart';
import '../features/language/letters/presentation/language_letters_screen.dart';
import '../features/language/syllables/presentation/language_syllables_screen.dart';
import '../features/language/words/presentation/language_words_screen.dart';
import '../features/language/pictures/presentation/language_pictures_screen.dart';

class LanguageCategoryScreen extends StatelessWidget {
  const LanguageCategoryScreen({super.key});

  static final _modules = [
    ModuleOption(
      label: 'Aprender Vocales',
      iconAsset: 'assets/images/icons/vowels.svg',
      fallbackIcon: Icons.record_voice_over,
      builder: (_) => const LanguageVowelsScreen(),
      color: Colors.purpleAccent,
    ),
    ModuleOption(
      label: 'Aprender Letras',
      iconAsset: 'assets/images/icons/letters.svg',
      fallbackIcon: Icons.font_download,
      builder: (_) => const LanguageLettersScreen(),
      color: Colors.blueGrey,
    ),
    ModuleOption(
      label: 'Pronunciar Sílabas',
      iconAsset: 'assets/images/icons/syllables.svg',
      fallbackIcon: Icons.speaker_phone,
      builder: (_) => const LanguageSyllablesScreen(),
      color: Colors.cyan,
    ),
    ModuleOption(
      label: 'Palabras Básicas',
      iconAsset: 'assets/images/icons/words.svg',
      fallbackIcon: Icons.auto_awesome,
      builder: (_) => const LanguageWordsScreen(),
      color: Colors.amber,
    ),
    ModuleOption(
      label: 'Imágenes y Palabras',
      iconAsset: 'assets/images/icons/pictures.svg',
      fallbackIcon: Icons.image,
      builder: (_) => const LanguagePicturesScreen(),
      color: Colors.lightGreen,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lenguaje')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ModuleMenuGrid(
          modules: _modules,
          cardBuilder: (module) => ModuleTile(
            option: module,
            onTap: () {
              if (module.builder != null) {
                Navigator.push(
                    context, MaterialPageRoute(builder: module.builder!));
              } else if (module.routeName != null) {
                Navigator.pushNamed(context, module.routeName!);
              }
            },
          ),
        ),
      ),
    );
  }
}
