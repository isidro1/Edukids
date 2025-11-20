import 'package:flutter/material.dart';

class DivideStatusBar extends StatelessWidget {
  final int score;
  final int step;
  const DivideStatusBar({super.key, required this.score, required this.step});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Puntos: $score', style: Theme.of(context).textTheme.titleMedium),
        Text('Dificultad: ${step + 1}',
            style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
