import 'package:flutter/material.dart';

class SumStatusBar extends StatelessWidget {
  final int score;
  final int difficulty;
  const SumStatusBar({
    super.key,
    required this.score,
    required this.difficulty,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Puntos: $score', style: Theme.of(context).textTheme.titleMedium),
        Text('Dificultad: ${difficulty + 1}',
            style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
