import 'package:flutter/material.dart';

class DivideStatusBar extends StatelessWidget {
  final int score;
  final int step;
  final int solved; // nuevo
  final int goal; // nuevo
  const DivideStatusBar(
      {super.key,
      required this.score,
      required this.step,
      required this.solved,
      required this.goal});

  @override
  Widget build(BuildContext context) {
    final p = goal == 0 ? 0.0 : (solved / goal).clamp(0, 1).toDouble();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Progreso: $solved/$goal',
                style: Theme.of(context).textTheme.titleMedium),
            Text('Puntos: $score',
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: p,
            minHeight: 10,
            backgroundColor: Colors.blueAccent.shade100,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blueAccent),
          ),
        ),
      ],
    );
  }
}
