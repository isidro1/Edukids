import 'package:flutter/material.dart';
import '../domain/fraction_explanation.dart';

// Badge para el título de cada paso
class _StepBadge extends StatelessWidget {
  final String text;
  final Color color;
  const _StepBadge(this.text, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

// Formateo de una línea detectando fracciones n/d y operadores
class _RichLine extends StatelessWidget {
  final String raw;
  const _RichLine(this.raw);

  @override
  Widget build(BuildContext context) {
    if (raw.startsWith('CANCEL: ')) {
      return _CancelLine(raw.substring(8));
    }
    final spans = <InlineSpan>[];
    final regex = RegExp(r'\b\d+/\d+\b');
    int lastIndex = 0;
    for (final m in regex.allMatches(raw)) {
      // texto antes de la fracción
      if (m.start > lastIndex) {
        spans.add(TextSpan(
          text: raw.substring(lastIndex, m.start),
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ));
      }
      // fracción
      final fracText = m.group(0)!;
      final parts = fracText.split('/');
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: _FractionMini(n: parts[0], d: parts[1]),
      ));
      lastIndex = m.end;
    }
    // texto restante
    if (lastIndex < raw.length) {
      spans.add(TextSpan(
        text: raw.substring(lastIndex),
        style: const TextStyle(fontSize: 14, color: Colors.black87),
      ));
    }
    return RichText(text: TextSpan(children: spans));
  }
}

// Widget especial para línea de cancelación
class _CancelLine extends StatelessWidget {
  final String data;
  const _CancelLine(this.data);

  @override
  Widget build(BuildContext context) {
    // formato: "N/D -> n/d (usamos X)"
    final arrowParts = data.split('->');
    if (arrowParts.length != 2) {
      return Text(data,
          style: const TextStyle(fontSize: 14, color: Colors.black87));
    }
    final leftPart = arrowParts[0].trim();
    final rightAndMeta = arrowParts[1].trim();
    final useMatch = RegExp(r'\(usamos (\d+)\)').firstMatch(rightAndMeta);
    final rightFrac =
        rightAndMeta.replaceAll(RegExp(r'\(usamos \d+\)'), '').trim();
    final leftPieces = leftPart.split('/');
    final rightPieces = rightFrac.split('/');
    final usado = useMatch != null ? useMatch.group(1) : '?';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StrikeFraction(
          n: leftPieces[0],
          d: leftPieces[1],
          color: Colors.redAccent,
        ),
        const SizedBox(width: 8),
        const Icon(Icons.arrow_forward, size: 20, color: Colors.black54),
        const SizedBox(width: 8),
        _FractionMini(n: rightPieces[0], d: rightPieces[1]),
        const SizedBox(width: 8),
        Text(' (usamos $usado)',
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black54)),
      ],
    );
  }
}

// Fracción original con tachado visual (cancelación)
class _StrikeFraction extends StatelessWidget {
  final String n;
  final String d;
  final Color color;
  const _StrikeFraction(
      {required this.n, required this.d, required this.color});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(n,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color.withOpacity(.85))),
            Container(
              height: 2,
              width: (n.length > d.length ? n.length : d.length) * 8.0,
              color: color.withOpacity(.6),
              margin: const EdgeInsets.symmetric(vertical: 2),
            ),
            Text(d,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color.withOpacity(.85))),
          ],
        ),
        Transform.rotate(
          angle: -0.5,
          child: Container(
            width: (n.length > d.length ? n.length : d.length) * 10.0,
            height: 2,
            color: color,
          ),
        ),
      ],
    );
  }
}

// Pequeña representación de fracción
class _FractionMini extends StatelessWidget {
  final String n;
  final String d;
  const _FractionMini({required this.n, required this.d});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(n,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
        Container(
          height: 2,
          width: (n.length > d.length ? n.length : d.length) * 8.0,
          color: Colors.black54,
          margin: const EdgeInsets.symmetric(vertical: 2),
        ),
        Text(d,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
      ],
    );
  }
}

// Panel completo de pasos (se le pasa cuántos mostrar)
class FractionStepsPanel extends StatelessWidget {
  final List<FractionExplanationStep> steps;
  final int visible;
  const FractionStepsPanel(
      {super.key, required this.steps, required this.visible});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = [Colors.teal, Colors.deepOrange, Colors.indigo, Colors.pink];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(
        key: ValueKey(visible),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...List.generate(visible, (i) {
            final s = steps[i];
            final c = colors[i % colors.length];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              decoration: BoxDecoration(
                color: c.withOpacity(.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.withOpacity(.4), width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _StepBadge('Paso ${i + 1}', c),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.darken(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...s.lines.map(
                    (l) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _RichLine(l),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// Extensión simple para oscurecer un color
extension on Color {
  Color darken([double amount = .25]) {
    final f = 1 - amount;
    return Color.fromARGB(
      alpha,
      (red * f).round(),
      (green * f).round(),
      (blue * f).round(),
    );
  }
}
