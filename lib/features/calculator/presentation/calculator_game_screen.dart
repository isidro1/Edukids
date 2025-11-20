import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../application/calculator_controller.dart';
import 'widgets/calculator_display.dart';
import 'widgets/calculator_operator_pad.dart';
import '../../../widgets/numeric_keypad.dart';
import '../../../widgets/help_dialog.dart';

class CalculatorGameFeatureScreen extends StatefulWidget {
  const CalculatorGameFeatureScreen({super.key});
  @override
  State<CalculatorGameFeatureScreen> createState() =>
      _CalculatorGameFeatureScreenState();
}

class _CalculatorGameFeatureScreenState
    extends State<CalculatorGameFeatureScreen> {
  final controller = CalculatorController();
  final AudioPlayer _audio = AudioPlayer();
  bool _missingAssetsNotified = false;

  @override
  void initState() {
    super.initState();
    controller.attach(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  Future<void> _playClick() async {
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/click.$e');
        await _audio.play(AssetSource('sounds/click.$e'));
        return;
      } catch (_) {}
    }
    if (!_missingAssetsNotified && mounted) {
      _missingAssetsNotified = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontró click.(mp3|wav)')),
      );
    }
  }

  void _onNumericInput(String v) {
    _playClick();
    if (v == 'del') {
      controller.deleteLast();
    } else {
      controller.appendDigit(v);
    }
  }

  Future<void> _onSubmit() async {
    await _playClick();
    controller.compute();
  }

  void _onOperator(String op) {
    _playClick();
    controller.appendOperator(op);
  }

  void _clearAll() {
    _playClick();
    controller.clearAll();
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => HelpDialog(
        title: 'Ayuda - Calculadora',
        instructions: [
          'Ingresa números con el teclado.',
          'Usa + - × ÷ para operaciones básicas.',
          'Pulsa "=" para ver el resultado.',
          'Pulsa C para limpiar.',
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            CalculatorDisplay(
                input: controller.input, result: controller.result),
            const SizedBox(height: 20),
            NumericKeypad(onInput: _onNumericInput, onSubmit: _onSubmit),
            const SizedBox(height: 12),
            CalculatorOperatorPad(onOp: _onOperator, onClear: _clearAll),
          ],
        ),
      ),
    );
  }
}
