import 'package:flutter/material.dart';

class SumStatusBar extends StatelessWidget {
  final int score;
  final int difficulty;
  final int solved; // nuevo
  final int goal; // nuevo
  const SumStatusBar({
    super.key,
    required this.score,
    required this.difficulty,
    required this.solved,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final p = goal == 0 ? 0.0 : (solved / goal).clamp(0, 1).toDouble();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Progreso: $solved/$goal',
            style: Theme.of(context).textTheme.titleMedium),
        Text('Puntos: $score', style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
