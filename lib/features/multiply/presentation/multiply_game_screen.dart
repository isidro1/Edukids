import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../application/multiply_controller.dart';
import 'widgets/multiply_status_bar.dart';
import '../../../widgets/numeric_keypad.dart';
import '../../../widgets/animated_feedback.dart';
import '../../../widgets/help_dialog.dart';
import '../../../services/audio_service.dart';
import '../../../services/feedback_service.dart';

class MultiplyGameFeatureScreen extends StatefulWidget {
  const MultiplyGameFeatureScreen({super.key});
  @override
  State<MultiplyGameFeatureScreen> createState() =>
      _MultiplyGameFeatureScreenState();
}

class _MultiplyGameFeatureScreenState extends State<MultiplyGameFeatureScreen>
    with SingleTickerProviderStateMixin {
  final controller = MultiplyController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final audio = AudioService.instance;
  final feedback = FeedbackService.instance;
  bool _muted = false;
  bool _missingAssetsNotified = false;
  bool? _isCorrect;
  String _userAnswer = '';
  List<int>? _suggestions; // nuevo estado local visible
  bool _showSuggestions = false; // toggle
  late AnimationController _feedbackController;

  @override
  void initState() {
    super.initState();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    controller.attachListener(() {
      if (mounted) setState(() {});
    });
    controller.init();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playClick() async {
    if (_muted) return;
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/click.$e');
        await _audioPlayer.play(AssetSource('sounds/click.$e'));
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

  Future<void> _playSfx(String name) async {
    if (_muted) return;
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/$name.$e');
        await _audioPlayer.play(AssetSource('sounds/$name.$e'));
        return;
      } catch (_) {}
    }
  }

  void _handleInput(String value) {
    _playClick();
    if (controller.locked && value != 'del') return;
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
    await _playClick();
    final res = controller.submit(_userAnswer);
    if (res == null) return;
    _isCorrect = res;
    _feedbackController.forward(from: 0);
    if (res) {
      audio.play('correct');
      feedback.success();
      final isLast = controller.finished; // antes: controller.finished()
      if (isLast) {
        Future.delayed(const Duration(milliseconds: 300), () {
          _showFinishedDialog();
          _userAnswer = '';
          _isCorrect = null;
        });
      } else {
        Timer(const Duration(milliseconds: 450), () {
          controller.next();
          _suggestions = null;
          _showSuggestions = false;
          _userAnswer = '';
          _isCorrect = null;
        });
      }
    } else {
      audio.play('wrong');
      feedback.fail();
      setState(() {
        _userAnswer = '';
        controller.retryClear();
        _isCorrect = null;
      });
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(
        title: 'Ayuda - Multiplicación',
        instructions: [
          'Selecciona tabla o modo aleatorio.',
          'Ingresa el resultado correcto y confirma con "=".',
          'Avanza hasta completar 10 ejercicios.',
          'Revisa tu progreso y puntos.',
        ],
      ),
    );
  }

  void _changeTable(int? t) {
    controller.updateSettings(table: t, random: controller.randomOrder);
    _userAnswer = '';
    _isCorrect = null;
    _suggestions = null; // limpiar
    _showSuggestions = false;
    setState(() {});
  }

  void _changeMode(bool random) {
    controller.updateSettings(table: controller.selectedTable, random: random);
    _userAnswer = '';
    _isCorrect = null;
    _suggestions = null;
    _showSuggestions = false;
    setState(() {});
  }

  void _changeDifficulty(int level) {
    controller.updateDifficulty(level);
    _userAnswer = '';
    _isCorrect = null;
    _suggestions = null;
    _showSuggestions = false;
    setState(() {});
  }

  void _showFinishedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('¡Sesión completada!'),
        content: Text(
          'Dificultad: ${controller.difficultyName()}\n'
          'Ejercicios: ${controller.sessionLength}\n'
          'Aciertos: ${controller.solved}\n'
          'Puntos: ${controller.score}',
        ),
        actions: [
          if (controller.difficultyLevel < 2)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                controller.increaseDifficulty();
                _userAnswer = '';
                _isCorrect = null;
                setState(() {});
              },
              child: const Text('Subir dificultad'),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.restartSession();
              _userAnswer = '';
              _isCorrect = null;
              _suggestions = null;
              _showSuggestions = false;
              setState(() {});
            },
            child: const Text('Repetir'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _toggleSuggestions() {
    setState(() {
      _showSuggestions = !_showSuggestions;
      if (_showSuggestions) {
        controller.refreshSuggestions(); // usa nuevo método del controlador
        _suggestions = controller.lastSuggestions;
      } else {
        _suggestions = null;
      }
    });
  }

  void _applySuggestion(int value) {
    setState(() {
      _userAnswer = value.toString();
    });
  }

  void _showConfigSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        final theme = Theme.of(context);
        return StatefulBuilder(
          builder: (context, modalSetState) {
            Widget tableButtons() {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _bigTableButton(
                      label: 'Aleatoria',
                      selected: controller.selectedTable == null,
                      onTap: () {
                        _changeTable(null);
                        modalSetState(() {});
                      },
                      color: Colors.orange,
                    ),
                    ...List.generate(10, (i) {
                      final t = i + 1;
                      return _bigTableButton(
                        label: '×$t',
                        selected: controller.selectedTable == t,
                        onTap: () {
                          _changeTable(t);
                          modalSetState(() {});
                        },
                        color: Colors.deepPurple,
                      );
                    }),
                  ],
                ),
              );
            }

            Widget difficultyButtons() {
              return Row(
                children: [
                  _difficultyButtonSheet('Fácil', 0, modalSetState),
                  _difficultyButtonSheet('Normal', 1, modalSetState),
                  _difficultyButtonSheet('Difícil', 2, modalSetState),
                ],
              );
            }

            Widget modeToggle() {
              final random = controller.randomOrder;
              return ElevatedButton.icon(
                onPressed: () {
                  _changeMode(!random);
                  modalSetState(() {});
                },
                icon: Icon(random ? Icons.shuffle : Icons.list_alt,
                    color: Colors.white),
                label: Text(random ? 'Aleatorio' : 'Secuencial',
                    style: const TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: random ? Colors.pinkAccent : Colors.blueGrey,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.tune_rounded,
                          color: Colors.deepPurple),
                      title: Text('Configuración',
                          style: theme.textTheme.titleMedium),
                      subtitle: const Text('Elige tabla, dificultad y modo'),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const Divider(),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Tablas', style: theme.textTheme.titleSmall),
                    ),
                    const SizedBox(height: 8),
                    tableButtons(),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child:
                          Text('Dificultad', style: theme.textTheme.titleSmall),
                    ),
                    const SizedBox(height: 8),
                    difficultyButtons(),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Modo', style: theme.textTheme.titleSmall),
                    ),
                    const SizedBox(height: 8),
                    modeToggle(),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          controller.updateSettings(
                            table: controller.selectedTable,
                            random: controller.randomOrder,
                          );
                          _userAnswer = '';
                          _isCorrect = null;
                          setState(() {});
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reiniciar sesión'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _difficultyButton(String text, int level) {
    final selected = controller.difficultyLevel == level;
    final colors = [Colors.green, Colors.orange, Colors.redAccent];
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: () => _changeDifficulty(level),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                selected ? colors[level] : colors[level].withOpacity(0.4),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }

  Widget _difficultyButtonSheet(
      String text, int level, void Function(void Function()) modalSetState) {
    final selected = controller.difficultyLevel == level;
    final colors = [Colors.green, Colors.orange, Colors.redAccent];
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: () {
            _changeDifficulty(level);
            modalSetState(() {});
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                selected ? colors[level] : colors[level].withOpacity(0.4),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeToggle() {
    final random = controller.randomOrder;
    return ElevatedButton.icon(
      onPressed: () => _changeMode(!random),
      icon: Icon(random ? Icons.shuffle : Icons.list_alt, color: Colors.white),
      label: Text(random ? 'Aleatorio' : 'Secuencial',
          style: const TextStyle(color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: random ? Colors.pinkAccent : Colors.blueGrey,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = controller.current;
    final historyToShow = controller.history.reversed.toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Multiplicación'),
          actions: [
            IconButton(
              icon: Icon(audio.isMuted ? Icons.volume_off : Icons.volume_up),
              onPressed: () => setState(() => audio.setMuted(!audio.isMuted)),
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
        body: TabBarView(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.deepPurple.shade100,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          controller.selectedTable == null
                                              ? 'Aleatoria'
                                              : 'Tabla ${controller.selectedTable}',
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          controller.difficultyName(),
                                          style: const TextStyle(
                                            color: Colors
                                                .black87, // antes: Colors.black54
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          controller.rewardStars().join(),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _showConfigSheet,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 12),
                                  ),
                                  child: const Icon(Icons.tune_rounded,
                                      color: Colors.white),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            MultiplyStatusBar(
                              solved: controller.solved,
                              goal: controller.sessionLength,
                              score: controller.score,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('¿Cuánto es?',
                                    style: theme.textTheme.headlineMedium),
                                ElevatedButton.icon(
                                  onPressed: _toggleSuggestions,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _showSuggestions
                                        ? Colors.orange
                                        : Colors.grey.shade600,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                  ),
                                  icon: Icon(
                                    _showSuggestions
                                        ? Icons.lightbulb
                                        : Icons.lightbulb_outline,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  label: Text(
                                    _showSuggestions ? 'Ocultar' : 'Pistas',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildNumberBox(current.a),
                                Text(' × ',
                                    style: theme.textTheme.headlineMedium),
                                _buildNumberBox(current.b),
                                Text(' = ',
                                    style: theme.textTheme.headlineMedium),
                                _buildAnswerBox(_userAnswer),
                              ],
                            ),
                            if (_showSuggestions && _suggestions != null) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: _suggestions!.map(
                                  (v) {
                                    final isSelected =
                                        _userAnswer == v.toString();
                                    return GestureDetector(
                                      onTap: () => _applySuggestion(v),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.orangeAccent.shade100
                                              : Colors.orange.shade50,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: isSelected
                                                ? Colors.orangeAccent
                                                : Colors.orange.shade300,
                                            width: 2,
                                          ),
                                        ),
                                        child: Text(
                                          v.toString(),
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.orange.shade800,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ).toList(),
                              ),
                            ],
                            const SizedBox(height: 24),
                            NumericKeypad(
                              onInput: _handleInput,
                              onSubmit: _checkAnswer,
                            ),
                            const SizedBox(height: 16),
                            AnimatedFeedback(
                              isCorrect: _isCorrect,
                              animationController: _feedbackController,
                            ),
                            const SizedBox(height: 12),
                            Text('Puntuación: ${controller.score}',
                                style: theme.textTheme.headlineMedium),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: historyToShow.isEmpty
                  ? const Center(child: Text('Sin intentos todavía'))
                  : ListView.separated(
                      itemCount: historyToShow.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final h = historyToShow[i];
                        final correctResult = h.a * h.b;
                        final isOk = h.correct;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                isOk ? Colors.green : Colors.redAccent,
                            child: Icon(isOk ? Icons.check : Icons.close,
                                color: Colors.white, size: 20),
                          ),
                          title: Text(
                            '${h.a} × ${h.b} = ${h.userAnswer}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: isOk
                              ? Text(
                                  '${h.difficulty} • ${h.tableLabel} • Correcto')
                              : Text(
                                  '${h.difficulty} • ${h.tableLabel} • Correcto: $correctResult'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bigTableButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color : color.withOpacity(0.35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color, width: selected ? 3 : 1),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberBox(int number) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        number.toString(),
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildAnswerBox(String answer) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        answer,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}
