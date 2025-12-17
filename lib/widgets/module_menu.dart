import 'package:flutter/material.dart';

class ModuleOption {
  final String label;
  final String iconAsset;
  final IconData fallbackIcon;
  final Color color;
  final String? routeName;
  final WidgetBuilder? builder;

  const ModuleOption({
    required this.label,
    required this.iconAsset,
    required this.fallbackIcon,
    required this.color,
    this.routeName,
    this.builder,
  });
}

class ModuleMenuGrid extends StatelessWidget {
  final List<ModuleOption> modules;
  final Widget Function(ModuleOption) cardBuilder;

  const ModuleMenuGrid({
    super.key,
    required this.modules,
    required this.cardBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: modules.map(cardBuilder).toList(),
    );
  }
}
