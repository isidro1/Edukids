import 'package:flutter/material.dart';
import '../../../memory/domain/memory_card.dart';

class MemoryCardWidget extends StatelessWidget {
  final MemoryCard card;
  final bool flipped;
  final VoidCallback onTap;
  const MemoryCardWidget({
    super.key,
    required this.card,
    required this.flipped,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: flipped ? Colors.orangeAccent : Colors.deepPurple,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
          ],
        ),
        alignment: Alignment.center,
        child: flipped
            ? Text(card.emoji, style: const TextStyle(fontSize: 40))
            : const Icon(Icons.help_outline_rounded,
                color: Colors.white, size: 40),
      ),
    );
  }
}
