import 'package:flutter/services.dart';
import 'package:flutter/animation.dart';

class FeedbackService {
  FeedbackService._();
  static final instance = FeedbackService._();

  bool _hapticsEnabled = true;
  void setHaptics(bool v) => _hapticsEnabled = v;

  void success() {
    if (_hapticsEnabled) HapticFeedback.mediumImpact();
  }

  void fail() {
    if (_hapticsEnabled) HapticFeedback.lightImpact();
  }

  void animateForward(AnimationController c) {
    c.forward(from: 0);
  }
}
