import 'package:flutter/material.dart';

enum LanguagePracticeMode { listen, repeat, quiz }

extension LanguagePracticeModeX on LanguagePracticeMode {
  String get label {
    switch (this) {
      case LanguagePracticeMode.listen:
        return 'Escuchar';
      case LanguagePracticeMode.repeat:
        return 'Repetir';
      case LanguagePracticeMode.quiz:
        return 'Quiz';
    }
  }

  IconData get icon {
    switch (this) {
      case LanguagePracticeMode.listen:
        return Icons.hearing;
      case LanguagePracticeMode.repeat:
        return Icons.mic;
      case LanguagePracticeMode.quiz:
        return Icons.help_outline;
    }
  }

  String actionLabel({required bool revealed}) {
    switch (this) {
      case LanguagePracticeMode.listen:
        return 'Escuchar';
      case LanguagePracticeMode.repeat:
        return 'Repetir';
      case LanguagePracticeMode.quiz:
        return revealed ? 'Escuchar' : 'Descubrir';
    }
  }
}
