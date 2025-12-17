import 'package:flutter/material.dart';
import '../../../../services/tts_service.dart';

class LanguageModuleScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Color accentColor;
  final String instructionSpeech;
  final String progressLabel;
  const LanguageModuleScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.accentColor = Colors.purple,
    this.instructionSpeech = '',
    this.progressLabel = '',
  });
  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: [
        accentColor.withOpacity(.15),
        Colors.white,
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: accentColor),
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IntroCard(
              title: title,
              subtitle: subtitle,
              accentColor: accentColor,
              progressLabel: progressLabel,
              onListen: instructionSpeech.isEmpty
                  ? null
                  : () =>
                      TtsService.instance.speakInstruction(instructionSpeech),
            ),
            const SizedBox(height: 16),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class LanguageLearningCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final Color color;
  final VoidCallback? onListen;
  final String buttonLabel;
  final bool highlight;
  final double iconSize;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool showButton;
  final bool showButtonIcon;

  const LanguageLearningCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    this.icon,
    this.onListen,
    this.buttonLabel = 'Escuchar',
    this.highlight = false,
    this.iconSize = 42,
    this.titleStyle,
    this.subtitleStyle,
    this.showButton = true,
    this.showButtonIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(20);
    final content = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(.9), color.withOpacity(.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: Colors.white),
            const SizedBox(height: 8),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: titleStyle ??
                const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: subtitleStyle ??
                  const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
            ),
          ],
          if (onListen != null && showButton) ...[
            const SizedBox(height: 10),
            showButtonIcon
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      minimumSize: const Size(0, 34),
                    ),
                    onPressed: onListen,
                    icon: const Icon(Icons.volume_up, size: 18),
                    label: Text(buttonLabel),
                  )
                : FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      minimumSize: const Size(0, 34),
                    ),
                    onPressed: onListen,
                    child: Text(buttonLabel),
                  ),
          ],
        ],
      ),
    );

    final card = Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        splashColor: Colors.white24,
        onTap: onListen,
        child: content,
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          top: 8,
          right: 8,
          child: AnimatedOpacity(
            opacity: highlight ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(
              Icons.star,
              size: 20,
              color: Color(0xFFFFD54F),
            ),
          ),
        ),
      ],
    );
  }
}

class _IntroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback? onListen;
  final String progressLabel;

  const _IntroCard({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    this.onListen,
    this.progressLabel = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withOpacity(.3)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(.15),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('¡Hola!',
              style: TextStyle(
                  color: accentColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(subtitle,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          if (progressLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rate_rounded,
                      size: 18, color: accentColor.withOpacity(.75)),
                  const SizedBox(width: 6),
                  Text(
                    progressLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accentColor.withOpacity(.85),
                    ),
                  ),
                ],
              ),
            ),
          if (onListen != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onListen,
              icon: const Icon(Icons.volume_up, size: 18),
              label: const Text('Escuchar instrucción'),
              style: FilledButton.styleFrom(
                backgroundColor: accentColor.withOpacity(.12),
                foregroundColor: accentColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
