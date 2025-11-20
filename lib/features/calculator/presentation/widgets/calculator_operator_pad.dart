import 'package:flutter/material.dart';

class CalculatorOperatorPad extends StatelessWidget {
  final void Function(String op) onOp;
  final VoidCallback onClear;
  const CalculatorOperatorPad({
    super.key,
    required this.onOp,
    required this.onClear,
  });

  Widget _btn(String label, {Color? color, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.orangeAccent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        _btn('+', color: Colors.blueAccent, onTap: () => onOp('+')),
        _btn('-', color: Colors.blueAccent, onTap: () => onOp('-')),
        _btn('×', color: Colors.blueAccent, onTap: () => onOp('×')),
        _btn('÷', color: Colors.blueAccent, onTap: () => onOp('÷')),
        _btn('C', color: Colors.redAccent, onTap: onClear),
      ],
    );
  }
}
