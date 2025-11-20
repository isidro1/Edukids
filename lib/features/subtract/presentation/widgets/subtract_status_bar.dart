import 'package:flutter/material.dart';

class SubtractStatusBar extends StatelessWidget {
  final int solved;
  final int goal;
  final int score;
  const SubtractStatusBar({
    super.key,
    required this.solved,
    required this.goal,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final p = goal == 0 ? 0.0 : (solved / goal).clamp(0, 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
            minHeight: 12,
            backgroundColor: Colors.redAccent.shade100,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.redAccent),
          ),
        ),
      ],
    );
  }
}
