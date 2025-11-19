import 'dart:async';
import 'dart:math';
import 'dart:convert'; // asegurar import para top 5

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart'; // nuevo

import '../widgets/help_dialog.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  final List<_MemoryCard> _cards = [];
  final List<int> _flippedIndices = [];
  final Set<int> _matchedIndices = {};
  bool _allowFlip = true;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _score = 0;
  bool _muted = false; // nuevo: botón silencio
  bool _preview = false; // nuevo: vista previa inicial
  bool _missingAssetsNotified = false;

  // NUEVO: competencia/estadísticas
  int _moves = 0;
  int _seconds = 0;
  Timer? _timer;
  bool _timerRunning = false;

  int _level = 1; // 1=>8 pares, 2=>10 pares, 3=>12 pares...
  static const int _maxLevel = 3; // límite de niveles
  int _hints = 3;
  int _bestSeconds = -1; // -1 si no hay récord
  String _bestName = '';
  String _lastNickname = ''; // nuevo: apodo global reutilizable

  // Helpers de récords (top 5 por nivel)
  String _topKey(int level) => 'memory_top_$level';

  Future<List<Map<String, Object?>>> _loadTopList(int level) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_topKey(level));
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = json.decode(raw);
      final list = (decoded as List)
          .whereType<Map>()
          .map((e) => {
                'seconds': (e['seconds'] as num?)?.toInt(),
                'name': (e['name'] as String?) ?? '',
                'ts': (e['ts'] as num?)?.toInt(),
              })
          .where((m) => m['seconds'] != null)
          .toList();
      list.sort((a, b) => (a['seconds'] as int).compareTo(b['seconds'] as int));
      return list.take(5).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveTopList(int level, List<Map<String, Object?>> list) async {
    final prefs = await SharedPreferences.getInstance();
    list.sort((a, b) => (a['seconds'] as int).compareTo(b['seconds'] as int));
    await prefs.setString(_topKey(level), json.encode(list.take(5).toList()));
  }

  Future<String> _requestNickname() async {
    // Inicial vacío para que el niño escriba uno nuevo si quiere
    final controller = TextEditingController(text: '');
    final nick = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nuevo récord'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Apodo (opcional)',
              hintText: 'Escribe tu apodo',
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(''),
                child: const Text('Omitir')),
            TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(controller.text.trim()),
                child: const Text('Guardar')),
          ],
        );
      },
    );
    final trimmed = (nick ?? '').trim();
    if (trimmed.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('memory_last_nick', trimmed);
      _lastNickname = trimmed;
    }
    return trimmed;
  }

  Future<void> _maybeUpdateTopListForCurrentRun(
      {required String providedName}) async {
    // Usa solo el apodo ya capturado; no vuelve a pedir.
    final list = await _loadTopList(_level);
    final qualifies = list.length < 5 ||
        (list.isNotEmpty && _seconds < (list.last['seconds'] as int));
    if (!qualifies) return;
    list.add({
      'seconds': _seconds,
      'name': providedName,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
    await _saveTopList(_level, list);
  }

  @override
  void initState() {
    super.initState();
    _initCards();
  }

  @override
  void dispose() {
    _timer?.cancel(); // nuevo
    _audioPlayer.dispose();
    super.dispose();
  }

  // Pool más grande para niveles altos
  List<_MemoryCard> _buildBaseCards(int pairs) {
    const emojis = [
      '🔴',
      '🟢',
      '🔵',
      '🟡',
      '🟣',
      '🟠',
      '⭐',
      '💎',
      '🍎',
      '🍌',
      '🍇',
      '🍓',
      '🚗',
      '✈️',
      '🚲',
      '⚽',
      '🎈',
      '🧩'
    ];
    final use = emojis.take(pairs).toList();
    return List<_MemoryCard>.generate(
        use.length, (i) => _MemoryCard(id: i + 1, content: use[i]));
  }

  // Pares por nivel fijo: 1=>8, 2=>10, 3=>12
  int _pairsForLevel(int level) {
    const pairsByLevel = [8, 10, 12];
    final idx = (level - 1).clamp(0, pairsByLevel.length - 1);
    return pairsByLevel[idx];
  }

  int _gridColsForTotal(int totalCards) {
    // intenta una grilla lo más cuadrada posible
    final cols = max(4, (sqrt(totalCards)).ceil());
    return cols;
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    _bestSeconds = prefs.getInt('memory_best_time_$_level') ?? -1;
    _bestName = prefs.getString('memory_best_name_$_level') ?? '';
    _lastNickname = prefs.getString('memory_last_nick') ?? _lastNickname;
    if (mounted) setState(() {});
  }

  Future<void> _saveBest({required int seconds, String? name}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('memory_best_time_$_level', seconds);
    if (name != null) {
      await prefs.setString('memory_best_name_$_level', name);
      await prefs.setString('memory_last_nick', name); // persistir global
      _bestName = name;
      _lastNickname = name;
    }
    _bestSeconds = seconds;
    if (mounted) setState(() {});
  }

  void _startTimerIfNeeded() {
    if (_timerRunning) return;
    _timerRunning = true;
    _seconds = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds++);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timerRunning = false;
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$m:$ss';
  }

  // Agregar: formato de fecha para el leaderboard
  String _fmtDate(int ts) {
    if (ts <= 0) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(ts);
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  void _initCards() {
    final pairs = _pairsForLevel(_level);
    final baseCards = _buildBaseCards(pairs);

    _cards.clear();
    _cards.addAll([...baseCards, ...baseCards]);
    _cards.shuffle(Random());

    _flippedIndices.clear();
    _matchedIndices.clear();
    _score = 0;
    _moves = 0; // reset
    _seconds = 0; // reset
    _hints = 3; // reset
    _stopTimer(); // detener cronómetro
    _allowFlip = false; // bloquear durante la vista previa
    _preview = true; // activar vista previa
    setState(() {});

    _loadBest(); // cargar récord del nivel actual

    // mostrar vista previa 1.5s y luego ocultar
    Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _preview = false;
        _allowFlip = true;
      });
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

  // Reemplazar cualquier otra versión anterior de _onCardTap por esta
  void _onCardTap(int index) async {
    _playClickSound();
    if (!_allowFlip) return;
    if (_flippedIndices.contains(index) || _matchedIndices.contains(index))
      return;

    if (!_preview && !_timerRunning) _startTimerIfNeeded();

    setState(() {
      _flippedIndices.add(index);
    });

    if (_flippedIndices.length == 2) {
      _moves++;
      _allowFlip = false;
      final first = _flippedIndices[0];
      final second = _flippedIndices[1];

      if (_cards[first].id == _cards[second].id) {
        _matchedIndices.addAll(_flippedIndices);
        _score++;
        _playSfx('correct');
        HapticFeedback.mediumImpact();
        _flippedIndices.clear();
        _allowFlip = true;

        if (_matchedIndices.length == _cards.length) {
          _stopTimer();
          final isNewBest = _bestSeconds == -1 || _seconds < _bestSeconds;
          String savedName = '';
          if (isNewBest) {
            final nick = await _requestNickname();
            savedName = nick;
            await _saveBest(
                seconds: _seconds, name: nick.isEmpty ? null : nick);
          }
          await _maybeUpdateTopListForCurrentRun(providedName: savedName);
          _showWinDialog();
        }
      } else {
        _playSfx('wrong');
        HapticFeedback.lightImpact();
        Timer(const Duration(seconds: 1), () {
          if (!mounted) return;
          setState(() {
            _flippedIndices.clear();
            _allowFlip = true;
          });
        });
      }
    }
  }

  void _showWinDialog() {
    final timeText = _fmt(_seconds);
    final bestText = _bestSeconds >= 0 ? _fmt(_bestSeconds) : '--:--';
    final bestLine = _bestSeconds >= 0
        ? (_bestName.isNotEmpty ? '$bestText ($_bestName)' : bestText)
        : bestText;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('¡Felicidades!'),
          content: Text(
            'Nivel: $_level\nTiempo: $timeText\nMejor: $bestLine\nMovimientos: $_moves',
          ),
          actions: <Widget>[
            if (_level < _maxLevel)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _level = (_level + 1).clamp(1, _maxLevel);
                  });
                  _initCards();
                },
                child: const Text('Siguiente nivel'),
              ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _initCards();
              },
              child: const Text('Repetir'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Volver'),
            ),
          ],
        );
      },
    );
  }

  // Agregar: diálogo de ayuda
  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(
        title: 'Ayuda - Juego de Memoria',
        instructions: [
          'Encuentra las parejas de cartas iguales.',
          'Pulsa una carta para voltearla y ver su contenido.',
          'Luego, pulsa otra carta para intentar hacer pareja.',
          'Si las cartas coinciden, quedarán descubiertas.',
          'Si no coinciden, se voltearán nuevamente.',
          'Antes de empezar, verás una breve vista previa de todas las cartas.',
          'Encuentra todas las parejas para ganar.',
          '¡Diviértete y entrena tu memoria!',
        ],
      ),
    );
  }

  // Agregar: lógica de pista
  void _useHint() {
    if (!_allowFlip || _preview || _hints <= 0) return;

    final idToIdx = <int, List<int>>{};
    for (int i = 0; i < _cards.length; i++) {
      if (_matchedIndices.contains(i)) continue;
      idToIdx.putIfAbsent(_cards[i].id, () => []).add(i);
    }
    List<int>? pair;
    for (final entry in idToIdx.entries) {
      if (entry.value.length >= 2) {
        pair = entry.value.take(2).toList();
        break;
      }
    }
    if (pair == null) return;

    _hints--;
    _allowFlip = false;
    final a = pair[0], b = pair[1];
    final addedA = !_flippedIndices.contains(a);
    final addedB = !_flippedIndices.contains(b);
    setState(() {
      if (addedA) _flippedIndices.add(a);
      if (addedB) _flippedIndices.add(b);
    });

    Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        if (addedA) _flippedIndices.remove(a);
        if (addedB) _flippedIndices.remove(b);
        _allowFlip = true;
      });
    });
  }

  Future<void> _showLeaderboard() async {
    // Ajustar tipos a List<Map<String, Object? >>
    final prefs = await SharedPreferences.getInstance();
    final sections = <int, List<Map<String, Object?>>>{};
    for (int lvl = 1; lvl <= _maxLevel; lvl++) {
      final raw = prefs.getString(_topKey(lvl));
      if (raw == null) {
        sections[lvl] = [];
        continue;
      }
      try {
        final decoded = json.decode(raw) as List;
        final list = decoded
            .whereType<Map>()
            .map((e) => {
                  'seconds': (e['seconds'] as num?)?.toInt(),
                  'name': (e['name'] as String?) ?? '',
                  'ts': (e['ts'] as num?)?.toInt(),
                })
            .where((m) => m['seconds'] != null)
            .toList()
          ..sort(
              (a, b) => (a['seconds'] as int).compareTo(b['seconds'] as int));
        sections[lvl] = list.take(5).toList();
      } catch (_) {
        sections[lvl] = [];
      }
    }

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ListTile(
                  leading: Icon(Icons.emoji_events, color: Colors.amber),
                  title: Text('Récords de Memoria',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Top 5 por nivel'),
                ),
                const Divider(height: 1),
                for (int lvl = 1; lvl <= _maxLevel; lvl++) ...[
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple.shade100,
                      child: Text('$lvl',
                          style: const TextStyle(color: Colors.black)),
                    ),
                    title: Text('Nivel $lvl'),
                    subtitle: Text(sections[lvl]!.isEmpty
                        ? 'Sin registros'
                        : 'Mejores tiempos'),
                  ),
                  if (sections[lvl]!.isNotEmpty)
                    ...List.generate(sections[lvl]!.length, (i) {
                      final r = sections[lvl]![i];
                      final sec = (r['seconds'] as int? ?? 0);
                      final timeText = _fmt(sec);
                      final nick = (r['name'] as String).trim();
                      final ts = (r['ts'] as int? ?? 0);
                      final date = _fmtDate(ts);
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundColor:
                              i == 0 ? Colors.amber : Colors.grey.shade300,
                          child: Text('${i + 1}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black)),
                        ),
                        title: Text(timeText,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle:
                            Text(nick.isNotEmpty ? '$nick • $date' : date),
                      );
                    }),
                  const SizedBox(height: 8),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text('Cerrar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(int index) {
    final card = _cards[index];
    final bool isFlipped = _preview ||
        _flippedIndices.contains(index) ||
        _matchedIndices.contains(index);

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          color: isFlipped ? Colors.orangeAccent : Colors.deepPurple,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
          ],
        ),
        alignment: Alignment.center,
        child: isFlipped
            ? Text(
                card.content,
                style: const TextStyle(fontSize: 40),
              )
            : const Icon(Icons.help_outline_rounded,
                color: Colors.white, size: 40),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalCards = _cards.length;
    final int gridCount = _gridColsForTotal(totalCards); // dinámico
    return Scaffold(
      appBar: AppBar(
        title: const Text('Juego de Memoria'),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events_rounded),
            tooltip: 'Récords',
            onPressed: _showLeaderboard,
          ),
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
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reiniciar juego',
            onPressed: _initCards,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // NUEVA barra de estado: tiempo, movimientos, pistas y récord
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  const Icon(Icons.timer, size: 20),
                  const SizedBox(width: 6),
                  Text(_fmt(_seconds),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(width: 12),
                  const Icon(Icons.swap_vert, size: 20),
                  const SizedBox(width: 6),
                  Text('$_moves',
                      style: Theme.of(context).textTheme.titleMedium),
                ]),
                Row(children: [
                  const Icon(Icons.emoji_events, size: 20),
                  const SizedBox(width: 6),
                  Text(_bestSeconds >= 0 ? _fmt(_bestSeconds) : '--:--',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _hints > 0 ? _useHint : null,
                    icon: const Icon(Icons.lightbulb_outline),
                    label: Text('Pista ($_hints)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ]),
              ],
            ),
            const SizedBox(height: 12),
            Text('Nivel $_level',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                itemCount: _cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) => _buildCard(index),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryCard {
  final int id;
  final String content;

  _MemoryCard({required this.id, required this.content});
}
