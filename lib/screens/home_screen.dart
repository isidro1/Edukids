import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart'; // nuevo para rootBundle

import '../widgets/help_dialog.dart';

// Widget auxiliar: intenta cargar SVG y, si no existe, usa un Icon fallback
class _SafeSvg extends StatelessWidget {
  final String asset;
  final double size;
  final Color color;
  final IconData fallback;
  const _SafeSvg({
    required this.asset,
    required this.size,
    required this.color,
    required this.fallback,
  });

  static Future<bool> _exists(String path) async {
    try {
      await rootBundle.load(path);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _exists(asset),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.done &&
            (snap.data ?? false)) {
          return SvgPicture.asset(
            asset,
            color: color,
            colorBlendMode: BlendMode.srcIn,
            width: size,
            height: size,
          );
        }
        return Icon(fallback, color: color, size: size);
      },
    );
  }
}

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
    required IconData fallbackIcon, // nuevo
    required VoidCallback onPressed,
    required Color color,
  }) {
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.1).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.all(12),
          elevation: 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SafeSvg(
              // usar loader seguro con fallback
              asset: iconAsset,
              size: 48,
              color: Colors.white,
              fallback: fallbackIcon,
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
          ],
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
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: _menuItems
              .map(
                (item) => _buildMenuButton(
                  label: item.label,
                  iconAsset: item.iconAsset,
                  fallbackIcon: item.materialIcon, // nuevo
                  onPressed: () => Navigator.pushNamed(context, item.routeName),
                  color: item.color,
                ),
              )
              .toList(),
        ),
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
