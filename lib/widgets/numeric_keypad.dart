import 'package:flutter/material.dart';

class NumericKeypad extends StatelessWidget {
  final void Function(String) onInput;
  final Future<void> Function() onSubmit;

  const NumericKeypad({
    super.key,
    required this.onInput,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _row(context, ['1', '2', '3']),
        const SizedBox(height: 8),
        _row(context, ['4', '5', '6']),
        const SizedBox(height: 8),
        _row(context, ['7', '8', '9']),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKey(context, 'del', onTap: () => onInput('del'), isAction: true, icon: Icons.backspace_outlined),
            const SizedBox(width: 8),
            _buildKey(context, '0', onTap: () => onInput('0')),
            const SizedBox(width: 8),
            _buildKey(context, '=', onTap: () => onSubmit(), isPrimary: true),
          ],
        ),
      ],
    );
  }

  Widget _row(BuildContext context, List<String> labels) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < labels.length; i++) ...[
          _buildKey(context, labels[i], onTap: () => onInput(labels[i])),
          if (i < labels.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }

  Widget _buildKey(
    BuildContext context, String label, {
      required VoidCallback onTap,
      bool isPrimary = false,
      bool isAction = false,
      IconData? icon,
    }) {
    final theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;

    Color pastel(MaterialColor sw) => dark ? sw.shade700 : sw.shade100;
    Color strong(MaterialColor sw) => dark ? Colors.white : sw.shade800;

    late Color bg;
    late Color fg;

    if (isPrimary) {
      bg = dark ? Colors.green.shade600 : Colors.green;
      fg = Colors.white;
    } else if (isAction) {
      bg = pastel(Colors.red);
      fg = dark ? Colors.white : Colors.red.shade900;
    } else {
      late MaterialColor base;
      if (label == '1' || label == '2' || label == '3') {
        base = Colors.blue;
      } else if (label == '4' || label == '5' || label == '6') {
        base = Colors.teal;
      } else if (label == '7' || label == '8' || label == '9') {
        base = Colors.orange;
      } else {
        base = Colors.indigo; // '0'
      }
      bg = pastel(base);
      fg = strong(base);
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 76, minHeight: 64),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          alignment: Alignment.center,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 1.5,
        ),
        onPressed: onTap,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: icon != null
                ? Icon(icon, size: 26)
                : Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, height: 1.0, fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ),
    );
  }
}
