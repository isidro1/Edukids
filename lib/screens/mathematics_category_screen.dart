import 'package:flutter/material.dart';
import '../widgets/module_menu.dart';
import '../widgets/module_tile.dart';

class MathematicsCategoryScreen extends StatelessWidget {
  const MathematicsCategoryScreen({super.key});

  static const _modules = [
    ModuleOption(
      label: 'Suma',
      iconAsset: 'assets/images/icons/sum.svg',
      fallbackIcon: Icons.add,
      routeName: '/sum',
      color: Colors.green,
    ),
    ModuleOption(
      label: 'Resta',
      iconAsset: 'assets/images/icons/subtract.svg',
      fallbackIcon: Icons.remove,
      routeName: '/subtract',
      color: Colors.redAccent,
    ),
    ModuleOption(
      label: 'Multiplicación',
      iconAsset: 'assets/images/icons/multiply.svg',
      fallbackIcon: Icons.clear,
      routeName: '/multiply',
      color: Colors.deepPurple,
    ),
    ModuleOption(
      label: 'División',
      iconAsset: 'assets/images/icons/divide.svg',
      fallbackIcon: Icons.call_split,
      routeName: '/divide',
      color: Colors.blueAccent,
    ),
    ModuleOption(
      label: 'Fracciones',
      iconAsset: 'assets/images/icons/fractions.svg',
      fallbackIcon: Icons.pie_chart,
      routeName: '/fractions',
      color: Colors.deepOrange,
    ),
    ModuleOption(
      label: 'Memoria',
      iconAsset: 'assets/images/icons/memory.svg',
      fallbackIcon: Icons.memory,
      routeName: '/memory',
      color: Colors.orange,
    ),
    ModuleOption(
      label: 'Calculadora',
      iconAsset: 'assets/images/icons/calculator.svg',
      fallbackIcon: Icons.calculate,
      routeName: '/calculator',
      color: Colors.teal,
    ),
    ModuleOption(
      label: 'Retos Lógicos',
      iconAsset: 'assets/images/icons/logic.svg',
      fallbackIcon: Icons.psychology,
      routeName: '/logic',
      color: Colors.pinkAccent,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Matemáticas')),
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
