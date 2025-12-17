import 'package:flutter/material.dart';
import 'module_menu.dart';
import 'safe_svg.dart';

class ModuleTile extends StatelessWidget {
  final ModuleOption option;
  final VoidCallback onTap;

  const ModuleTile({super.key, required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              option.color.withOpacity(.85),
              option.color.withOpacity(.55)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: option.color.withOpacity(.30),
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
              asset: option.iconAsset,
              size: 50,
              color: Colors.white,
              fallback: option.fallbackIcon,
            ),
            const SizedBox(height: 12),
            Text(
              option.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Entrar',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
