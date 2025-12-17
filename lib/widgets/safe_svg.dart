import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SafeSvg extends StatelessWidget {
  final String asset;
  final double size;
  final Color color;
  final IconData fallback;

  const SafeSvg({
    super.key,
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
