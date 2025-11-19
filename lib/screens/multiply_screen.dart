import 'dart:math';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../widgets/numeric_keypad.dart';
import '../widgets/animated_feedback.dart';
import '../widgets/help_dialog.dart';

class MultiplyScreen extends StatefulWidget {
  const MultiplyScreen({super.key});

  @override
  State<MultiplyScreen> createState() => _MultiplyScreenState();
}

class _MultiplyScreenState extends State<MultiplyScreen>
    with SingleTickerProviderStateMixin {
  final Random _random = Random();
  late int _num1;
  late int _num2;
  String _userAnswer = '';
  int _score = 0;
  bool? _isCorrect;
  late AnimationController _feedbackController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _muted = false;
  bool _inputLocked = false;
  bool _missingAssetsNotified = false;
  // Progreso motivador y historial de resueltos
  int _goal = 10;
  int _solved = 0;
  final List<String> _history = [];

  // NUEVO: selección de tabla y modo
  int? _selectedTable; // null => Aleatoria (1..10)
  bool _randomOrder = true; // true => Aleatorio (salteado), false => Secuencial
  List<Map<String, int>> _problems = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    // Iniciar sesión por defecto: tabla aleatoria y orden aleatorio
    _setupSession();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // Configura una sesión de 10 ejercicios según la selección actual
  void _setupSession() {
    final List<Map<String, int>> problems = [];

    if (_selectedTable != null) {
      final table = _selectedTable!;
      final multipliers = List<int>.generate(10, (i) => i + 1);
      if (_randomOrder) multipliers.shuffle(_random);
      for (final m in multipliers) {
        problems.add({'a': table, 'b': m});
      }
    } else {
      // Tabla aleatoria: generar 10 ejercicios de entre 1..10 x 1..10 sin repetir
      final seen = <String>{};
      while (problems.length < 10) {
        final a = _random.nextInt(10) + 1;
        final b = _random.nextInt(10) + 1;
        final key = '$a x $b';
        if (seen.add(key)) problems.add({'a': a, 'b': b});
      }
      if (!_randomOrder) {
        // Ordenar para que sea "secuencial" (por tabla y luego por multiplicador)
        problems.sort((p1, p2) {
          final c = p1['a']!.compareTo(p2['a']!);
          return c != 0 ? c : p1['b']!.compareTo(p2['b']!);
        });
      }
    }

    setState(() {
      _problems = problems;
      _currentIndex = 0;
      _solved = 0;
      _score = 0;
      _goal = 10;
      _history.clear();
    });

    _generateProblem();
  }

  // Avanza al siguiente ejercicio o finaliza la sesión
  void _advanceProblem() {
    if (!mounted) return;
    if (_currentIndex + 1 >= _problems.length) {
      setState(() {
        _inputLocked = true; // bloquear entrada al finalizar
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Completaste las 10! 🎉'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      setState(() {
        _currentIndex++;
      });
      _generateProblem();
    }
  }

  void _generateProblem() {
    setState(() {
      if (_currentIndex < _problems.length && _problems.isNotEmpty) {
        _num1 = _problems[_currentIndex]['a']!;
        _num2 = _problems[_currentIndex]['b']!;
      } else {
        // Respaldo en caso de no tener sesión configurada
        _num1 = _random.nextInt(10) + 1;
        _num2 = _random.nextInt(10) + 1;
      }
      _userAnswer = '';
      _isCorrect = null;
      _inputLocked = false;
    });
  }

  Future<void> _playSfx(String name) async {
    if (_muted) return;
    try {
      String? ext;
      for (final e in ['mp3', 'wav']) {
        try {
          await rootBundle.load('assets/sounds/$name.$e');
          ext = e;
          break;
        } catch (_) {}
      }
      if (ext != null) {
        await _audioPlayer.play(AssetSource('sounds/$name.$ext'));
      } else if (!_missingAssetsNotified && mounted) {
        _missingAssetsNotified = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'No se encontraron sonidos (mp3 o wav) en assets/sounds/.')),
        );
      }
    } catch (_) {}
  }

  Future<void> _playClickSound() async {
    if (_muted) return;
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

  void _handleInput(String value) {
    // click en cualquier tecla del keypad
    _playClickSound();
    if (_inputLocked && value != 'del') return;
    setState(() {
      if (value == 'del') {
        if (_userAnswer.isNotEmpty) {
          _userAnswer = _userAnswer.substring(0, _userAnswer.length - 1);
        }
      } else {
        if (_userAnswer.length < 4) {
          _userAnswer += value;
        }
      }
    });
  }

  Future<void> _checkAnswer() async {
    // click para tecla "="
    await _playClickSound();
    if (_inputLocked) return;
    if (_userAnswer.isEmpty) return;
    final int? answer = int.tryParse(_userAnswer);
    if (answer == null) return;

    final bool correct = answer == _num1 * _num2;

    setState(() {
      _inputLocked = true;
      _isCorrect = correct;
      if (correct) {
        _score++;
        _solved++;
        _history.add('$_num1 × $_num2 = $answer');
        if (_history.length > 10) _history.removeAt(0);
      }
    });

    _feedbackController.forward(from: 0);

    if (correct) {
      if (!_muted) {
        _playSfx('correct');
      }
      HapticFeedback.mediumImpact();
      if (mounted && _solved % 5 == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡$_solved correctas! ⭐'),
            duration: const Duration(milliseconds: 900),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      // Avanzar más rápido a la siguiente pregunta
      Future.delayed(const Duration(milliseconds: 450), _advanceProblem);
    } else {
      if (!_muted) {
        _playSfx('wrong');
      }
      HapticFeedback.lightImpact();
      // Limpiar y permitir reintento inmediato
      setState(() {
        _userAnswer = '';
        _inputLocked = false;
      });
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(
        title: 'Ayuda - Juego de Multiplicación',
        instructions: [
          'Selecciona una tabla (o Aleatoria) y el modo (Secuencial o Aleatorio).',
          'Pulsa Iniciar para comenzar una sesión de 10 ejercicios.',
          'Usa el teclado numérico para ingresar el resultado y pulsa "=" para verificar.',
          'Si la respuesta es correcta, pasarás a la siguiente multiplicación.',
          'Completa las 10 para terminar la sesión.',
          '¡Diviértete aprendiendo a multiplicar!'
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (_goal == 0) ? 0.0 : (_solved / _goal).clamp(0, 1);
    final List<String> historyToShow = _history.reversed.toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Multiplicación'),
          actions: [
            IconButton(
              icon: Icon(
                  _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
              tooltip: _muted ? 'Activar sonido' : 'Silenciar',
              onPressed: () => setState(() => _muted = !_muted),
            ),
            IconButton(
              icon: const Icon(Icons.help_outline_rounded),
              tooltip: 'Ayuda',
              onPressed: _showHelp,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Practicar', icon: Icon(Icons.calculate_outlined)),
              Tab(text: 'Historial', icon: Icon(Icons.history_rounded)),
            ],
          ),
        ),
        body: SafeArea(
          bottom: true,
          child: TabBarView(
            children: [
              // TAB 1: Practicar
              Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Panel de controles
                      Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Column(
                            children: [
                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text('Tabla:'),
                                  DropdownButton<int?>(
                                    value: _selectedTable,
                                    isDense: true,
                                    items: [
                                      const DropdownMenuItem<int?>(
                                        value: null,
                                        child: Text('Aleatoria'),
                                      ),
                                      ...List.generate(10, (i) => i + 1).map(
                                        (t) => DropdownMenuItem<int?>(
                                          value: t,
                                          child: Text('$t'),
                                        ),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      _selectedTable = val;
                                      _setupSession();
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Modo:'),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      ChoiceChip(
                                        label: const Text('Secuencial'),
                                        selected: !_randomOrder,
                                        onSelected: (_) {
                                          _randomOrder = false;
                                          _setupSession();
                                        },
                                      ),
                                      ChoiceChip(
                                        label: const Text('Aleatorio'),
                                        selected: _randomOrder,
                                        onSelected: (_) {
                                          _randomOrder = true;
                                          _setupSession();
                                        },
                                      ),
                                    ],
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: _setupSession,
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: const Text('Iniciar'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      textStyle: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '¿Cuánto es?',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      // Progreso
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Progreso: $_solved/$_goal',
                              style: theme.textTheme.titleMedium),
                          const Text('⭐', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: progress.toDouble(),
                          minHeight: 12,
                          backgroundColor: Colors.deepPurple.shade100,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.deepPurple),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildNumberBox(_num1),
                          Text(' × ', style: theme.textTheme.headlineMedium),
                          _buildNumberBox(_num2),
                          Text(' = ', style: theme.textTheme.headlineMedium),
                          _buildAnswerBox(_userAnswer),
                        ],
                      ),
                      const SizedBox(height: 24),
                      NumericKeypad(
                        onInput: (value) {
                          _handleInput(value);
                        },
                        onSubmit: _checkAnswer,
                      ),
                      const SizedBox(height: 16),
                      AnimatedFeedback(
                        isCorrect: _isCorrect,
                        animationController: _feedbackController,
                      ),
                      const SizedBox(height: 12),
                      Text('Puntuación: $_score',
                          style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
              ),
              // TAB 2: Historial
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aciertos: $_score',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Expanded(
                      child: historyToShow.isEmpty
                          ? const Center(child: Text('Sin respuestas todavía'))
                          : ListView.separated(
                              itemCount: historyToShow.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) => ListTile(
                                leading: const Icon(Icons.check_circle,
                                    color: Colors.green),
                                title: Text(historyToShow[i]),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberBox(int number) {
    return Container(
      width: 70,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: const TextStyle(
            fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildAnswerBox(String answer) {
    return Container(
      width: 100,
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.deepPurple, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        answer,
        style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple),
      ),
    );
  }
}
