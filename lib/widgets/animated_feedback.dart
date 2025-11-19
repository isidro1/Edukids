import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AnimatedFeedback extends StatefulWidget {
  final bool? isCorrect;
  final AnimationController animationController;

  const AnimatedFeedback({
    super.key,
    required this.isCorrect,
    required this.animationController,
  });

  @override
  State<AnimatedFeedback> createState() => _AnimatedFeedbackState();
}

class _AnimatedFeedbackState extends State<AnimatedFeedback> with SingleTickerProviderStateMixin {
  late Animation<double> _scaleAnimation;
  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();

    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: widget.animationController, curve: Curves.elasticOut),
    );

    widget.animationController.addStatusListener((status) {
      if (status == AnimationStatus.forward && widget.isCorrect != null) {
        _playSound(widget.isCorrect!);
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimatedFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCorrect != oldWidget.isCorrect && widget.isCorrect != null) {
      widget.animationController.forward(from: 0);
    }
  }

  Future<void> _playSound(bool isCorrect) async {
    final String path = isCorrect ? 'sounds/correct.mp3' : 'sounds/wrong.mp3';
    try {
      await _player.play(AssetSource(path));
    } catch (_) {
      // Silenciar fallos si el asset no existe
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isCorrect == null) return const SizedBox.shrink();

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Icon(
        widget.isCorrect! ? Icons.check_circle_rounded : Icons.cancel_rounded,
        color: widget.isCorrect! ? Colors.green : Colors.redAccent,
        size: 72,
      ),
    );
  }
}
