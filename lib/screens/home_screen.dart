import 'package:flutter/material.dart';

import '../widgets/help_dialog.dart';
import '../screens/mathematics_category_screen.dart';
import '../screens/language_category_screen.dart';
import '../widgets/safe_svg.dart';

// Widget auxiliar: intenta cargar SVG y, si no existe, usa un Icon fallback
// class _SafeSvg extends StatelessWidget {
//   final String asset;
//   final double size;
//   final Color color;
//   final IconData fallback;
//   const _SafeSvg({
//     required this.asset,
//     required this.size,
//     required this.color,
//     required this.fallback,
//   });
//
//   static Future<bool> _exists(String path) async {
//     try {
//       await rootBundle.load(path);
//       return true;
//     } catch (_) {
//       return false;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<bool>(
//       future: _exists(asset),
//       builder: (context, snap) {
//         if (snap.connectionState == ConnectionState.done &&
//             (snap.data ?? false)) {
//           return SvgPicture.asset(
//             asset,
//             color: color,
//             colorBlendMode: BlendMode.srcIn,
//             width: size,
//             height: size,
//           );
//         }
//         return Icon(fallback, color: color, size: size);
//       },
//     );
//   }
// }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(
        title: 'Ayuda - Pantalla Principal',
        instructions: [
          'Esta es la pantalla principal donde puedes elegir el juego o herramienta.',
          'Pulsa cualquier botón colorido para comenzar a jugar o practicar.',
          'Cada juego tiene su propia ayuda para guiarte.',
          'Diviértete aprendiendo matemáticas y lógica!',
        ],
      ),
    );
  }

  Widget _buildMenuButton({
    required String label,
    required String iconAsset,
    required IconData fallbackIcon,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return ScaleTransition(
      scale: Tween(begin: 0.95, end: 1.05).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
      ),
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(.85), color.withOpacity(.55)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(.30),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SafeSvg(
                asset: iconAsset,
                size: 50,
                color: Colors.white,
                fallback: fallbackIcon,
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Jugar',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  final List<_MenuItem> _menuItems = [
    _MenuItem(
      label: 'Suma',
      iconAsset: 'assets/images/icons/sum.svg',
      routeName: '/sum',
      color: Colors.green,
      materialIcon: Icons.add, // fallback
    ),
    _MenuItem(
      label: 'Resta',
      iconAsset: 'assets/images/icons/subtract.svg',
      routeName: '/subtract',
      color: Colors.redAccent,
      materialIcon: Icons.remove,
    ),
    _MenuItem(
      label: 'Multiplicación',
      iconAsset: 'assets/images/icons/multiply.svg',
      routeName: '/multiply',
      color: Colors.deepPurple,
      materialIcon: Icons.clear, // símbolo ×
    ),
    _MenuItem(
      label: 'División',
      iconAsset: 'assets/images/icons/divide.svg',
      routeName: '/divide',
      color: Colors.blueAccent,
      materialIcon: Icons.call_split, // aproximado
    ),
    _MenuItem(
      label: 'Fracciones',
      iconAsset: 'assets/images/icons/fractions.svg',
      routeName: '/fractions', // se mantiene
      color: Colors.deepOrange,
      materialIcon: Icons.pie_chart,
    ),
    _MenuItem(
      label: 'Memoria',
      iconAsset: 'assets/images/icons/memory.svg',
      routeName: '/memory',
      color: Colors.orange,
      materialIcon: Icons.memory,
    ),
    _MenuItem(
      label: 'Calculadora',
      iconAsset: 'assets/images/icons/calculator.svg',
      routeName: '/calculator',
      color: Colors.teal,
      materialIcon: Icons.calculate,
    ),
    _MenuItem(
      label: 'Retos Lógicos',
      iconAsset: 'assets/images/icons/logic.svg',
      routeName: '/logic',
      color: Colors.pinkAccent,
      materialIcon: Icons.psychology, // bombilla/cerebro
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edukids'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'Ayuda',
            onPressed: _showHelp,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  const Text('🧠', style: TextStyle(fontSize: 40)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Aprende jugando',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.orange.shade800)),
                        Text(
                          'Elige una actividad para practicar cálculo, memoria y lógica.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.orange.shade700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: ListView(
                children: [
                  _CategoryCard(
                    emoji: '📘',
                    title: 'Matemáticas',
                    description: 'Números, operaciones y lógica divertida.',
                    colors: [Colors.blue.shade400, Colors.blue.shade200],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MathematicsCategoryScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _CategoryCard(
                    emoji: '🗣️',
                    title: 'Lenguaje',
                    description: 'Aprende vocales, letras y nuevas palabras.',
                    colors: [Colors.purple.shade400, Colors.purple.shade200],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LanguageCategoryScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String label;
  final String iconAsset;
  final String routeName;
  final Color color;
  final IconData materialIcon; // nuevo fallback

  const _MenuItem({
    required this.label,
    required this.iconAsset,
    required this.routeName,
    required this.color,
    required this.materialIcon,
  });
}

class _CategoryCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String description;
  final List<Color> colors;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.emoji,
    required this.title,
    required this.description,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(.30),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 42)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 32),
          ],
        ),
      ),
    );
  }
}
