import 'package:flutter/material.dart';

class MemoryStatusBar extends StatelessWidget {
  final int seconds;
  final int moves;
  final int hints;
  final String bestText;
  final VoidCallback onHint;
  const MemoryStatusBar({
    super.key,
    required this.seconds,
    required this.moves,
    required this.hints,
    required this.bestText,
    required this.onHint,
  });

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$m:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [
          const Icon(Icons.timer, size: 20),
          const SizedBox(width: 6),
          Text(_fmt(seconds), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(width: 12),
          const Icon(Icons.swap_vert, size: 20),
          const SizedBox(width: 6),
          Text('$moves', style: Theme.of(context).textTheme.titleMedium),
        ]),
        Row(children: [
          const Icon(Icons.emoji_events, size: 20),
          const SizedBox(width: 6),
          Text(bestText, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: hints > 0 ? onHint : null,
            icon: const Icon(Icons.lightbulb_outline),
            label: Text('Pista ($hints)'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ]),
      ],
    );
  }
}
