import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../widgets/numeric_keypad.dart';
import '../widgets/help_dialog.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _input = '';
  String _result = '';
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _missingAssetsNotified = false;

  Future<void> _playClickSound() async {
    try {
      String? ext;
      for (final e in ['mp3', 'wav']) {
        try {
          await rootBundle.load('assets/sounds/click.$e');
          ext = e;
          break;
        } catch (_) {}
      }
      if (ext != null) {
        await _audioPlayer.play(AssetSource('sounds/click.$ext'));
      } else if (!_missingAssetsNotified && mounted) {
        _missingAssetsNotified = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('No se encontró click.(mp3|wav) en assets/sounds/.')),
        );
      }
    } catch (_) {}
  }

  void _onButtonPressed(String value) {
    _playClickSound();
    setState(() {
      if (value == 'C') {
        _input = '';
        _result = '';
      } else if (value == '=') {
        _calculateResult();
      } else {
        _input += value;
      }
    });
  }

  void _calculateResult() {
    try {
      final expression = _input.replaceAll('×', '*').replaceAll('÷', '/');
      final res = _evaluateExpression(expression);
      _result = res.toString();
    } catch (e) {
      _result = 'Error';
    }
  }

  double _evaluateExpression(String expr) {
    // Very simple parser using Dart's expression evaluation
    // Since Flutter does not have native expression evaluation,
    // we implement a basic one for +, -, *, /
    // For production, use a package like math_expressions.
    // Here we will use a simple approach with RegExp and eval is not available.
    // Instead, use the 'expression_language' package or math_expressions.
    // For simplicity, implement a basic parser for simple expressions.

    // We'll use the 'math_expressions' package for safety and simplicity.

    // Since no external package allowed here, implement a quick parser:

    // This basic parser only supports +, -, *, / with no parenthesis.

    final tokens = <String>[];
    final buffer = StringBuffer();
    for (int i = 0; i < expr.length; i++) {
      final c = expr[i];
      if ('+-*/'.contains(c)) {
        if (buffer.isNotEmpty) {
          tokens.add(buffer.toString());
          buffer.clear();
        }
        tokens.add(c);
      } else {
        buffer.write(c);
      }
    }
    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    }

    double total = double.tryParse(tokens[0]) ?? 0;
    for (int i = 1; i < tokens.length; i += 2) {
      final op = tokens[i];
      final next = double.tryParse(tokens[i + 1]) ?? 0;
      if (op == '+') {
        total += next;
      } else if (op == '-') {
        total -= next;
      } else if (op == '*') {
        total *= next;
      } else if (op == '/') {
        total /= next;
      }
    }
    return total;
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(
        title: 'Ayuda - Calculadora',
        instructions: [
          'Usa los botones para ingresar números y operaciones.',
          'Pulsa "=" para calcular el resultado.',
          'Pulsa "C" para limpiar la entrada.',
          'Puedes usar +, -, ×, ÷ para las operaciones básicas.',
          'Diviértete calculando!',
        ],
      ),
    );
  }

  void _appendOperator(String op) {
    _playClickSound();
    if (_input.isEmpty) return;
    const ops = ['+', '-', '×', '÷'];
    if (ops.contains(_input.characters.last)) {
      // reemplazar el último operador por el nuevo
      _input = _input.substring(0, _input.length - 1) + op;
    } else {
      _input += op;
    }
    setState(() {});
  }

  void _onNumericInput(String value) {
    _playClickSound();
    setState(() {
      if (value == 'del') {
        if (_input.isNotEmpty) {
          _input = _input.substring(0, _input.length - 1);
        }
      } else {
        _input += value; // dígitos
      }
    });
  }

  Future<void> _onSubmit() async {
    await _playClickSound();
    _calculateResult();
    if (mounted) setState(() {});
  }

  Widget _buildButton(String label,
      {Color? color, double fontSize = 28, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: ElevatedButton(
        onPressed: onTap ?? () => _onButtonPressed(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.orangeAccent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
        ),
        child: Text(
          label,
          style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'Ayuda',
            onPressed: _showHelp,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(2, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _input,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(color: Colors.orange.shade900),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _result,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            NumericKeypad(
              onInput: _onNumericInput, // maneja 0-9 y 'del'
              onSubmit: _onSubmit, // maneja '='
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _buildButton('+',
                    color: Colors.blueAccent,
                    fontSize: 24,
                    onTap: () => _appendOperator('+')),
                _buildButton('-',
                    color: Colors.blueAccent,
                    fontSize: 24,
                    onTap: () => _appendOperator('-')),
                _buildButton('×',
                    color: Colors.blueAccent,
                    fontSize: 24,
                    onTap: () => _appendOperator('×')),
                _buildButton('÷',
                    color: Colors.blueAccent,
                    fontSize: 24,
                    onTap: () => _appendOperator('÷')),
                _buildButton('C', color: Colors.redAccent, fontSize: 22,
                    onTap: () {
                  _playClickSound();
                  setState(() {
                    _input = '';
                    _result = '';
                  });
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
