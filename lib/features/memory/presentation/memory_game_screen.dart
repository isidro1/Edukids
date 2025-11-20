import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'widgets/memory_card_widget.dart';
import 'widgets/memory_status_bar.dart';
import 'widgets/memory_leaderboard_sheet.dart';
import '../../memory/application/memory_game_controller.dart';
import '../../memory/domain/memory_record.dart';
import '../../../widgets/help_dialog.dart';

class MemoryGameFeatureScreen extends StatefulWidget {
  const MemoryGameFeatureScreen({super.key});
  @override
  State<MemoryGameFeatureScreen> createState() =>
      _MemoryGameFeatureScreenState();
}

class _MemoryGameFeatureScreenState extends State<MemoryGameFeatureScreen> {
  final controller = MemoryGameController();
  final AudioPlayer _audio = AudioPlayer();
  bool _muted = false;
  bool _missingAssetsNotified = false;

  @override
  void initState() {
    super.initState();
    controller.attachListener(() {
      if (mounted) setState(() {});
    });
    controller.init();
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  Future<void> _playClick() async {
    if (_muted) return;
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/click.$e');
        await _audio.play(AssetSource('sounds/click.$e'));
        return;
      } catch (_) {}
    }
    if (!_missingAssetsNotified && mounted) {
      _missingAssetsNotified = true;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Falta click.(mp3|wav)')));
    }
  }

  Future<void> _playSfx(String name) async {
    if (_muted) return;
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/$name.$e');
        await _audio.play(AssetSource('sounds/$name.$e'));
        return;
      } catch (_) {}
    }
  }

  void _onCardTap(int i) async {
    await _playClick();
    final res = controller.tapCard(i);
    // setState() ya lo hace el listener
    if (res == true) {
      _playSfx('correct');
      HapticFeedback.mediumImpact();
      if (controller.isFinished()) _onGameFinished();
    } else if (res == false) {
      _playSfx('wrong');
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _onGameFinished() async {
    String nick = '';
    final isBest = controller.bestSeconds == -1 ||
        controller.seconds < controller.bestSeconds;
    if (isBest) {
      nick = await _askNick();
      await controller.saveIfBest(nick);
    }
    await controller.saveTop(nick);
    setState(() {});
    _showWinDialog();
  }

  Future<String> _askNick() async {
    final txt = TextEditingController();
    final nick = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nuevo récord'),
        content: TextField(
            controller: txt,
            decoration: const InputDecoration(labelText: 'Apodo (opcional)')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, ''),
              child: const Text('Omitir')),
          TextButton(
              onPressed: () => Navigator.pop(context, txt.text.trim()),
              child: const Text('Guardar')),
        ],
      ),
    );
    return (nick ?? '').trim();
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$m:$ss';
  }

  void _showWinDialog() {
    final best = controller.bestSeconds >= 0
        ? '${_fmt(controller.bestSeconds)}${controller.bestName.isNotEmpty ? ' (${controller.bestName})' : ''}'
        : '--:--';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¡Felicidades!'),
        content: Text(
            'Nivel: ${controller.level}\nTiempo: ${_fmt(controller.seconds)}\nMejor: $best\nMovimientos: ${controller.moves}'),
        actions: [
          if (controller.level < MemoryGameController.maxLevel)
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await controller.nextLevel();
                setState(() {});
              },
              child: const Text('Siguiente nivel'),
            ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await controller.resetForLevel();
              setState(() {});
            },
            child: const Text('Repetir'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Volver'),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => HelpDialog(
        title: 'Ayuda - Juego de Memoria',
        instructions: [
          'Encuentra parejas.',
          'Observa la vista previa inicial.',
          'Usa pistas si te bloqueas.',
          'Mejora tu tiempo y movimientos.',
        ],
      ),
    );
  }

  Future<void> _showLeaderboard() async {
    final map = <int, List<MemoryRecord>>{};
    for (int lvl = 1; lvl <= MemoryGameController.maxLevel; lvl++) {
      map[lvl] = await controller.storage.loadTop(lvl);
    }
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => MemoryLeaderboardSheet(
          data: map, maxLevel: MemoryGameController.maxLevel),
    );
  }

  void _useHint() {
    if (controller.hints <= 0 || !controller.allowFlip || controller.preview)
      return;
    final ids = <int, List<int>>{};
    for (int i = 0; i < controller.cards.length; i++) {
      if (controller.matched.contains(i)) continue;
      ids.putIfAbsent(controller.cards[i].id, () => []).add(i);
    }
    List<int>? pair;
    for (final e in ids.entries) {
      if (e.value.length >= 2) {
        pair = e.value.take(2).toList();
        break;
      }
    }
    if (pair == null) return;
    controller.hints--;
    controller.allowFlip = false;
    final a = pair[0], b = pair[1];
    final addA = !controller.flipped.contains(a);
    final addB = !controller.flipped.contains(b);
    if (addA) controller.flipped.add(a);
    if (addB) controller.flipped.add(b);
    setState(() {});
    Timer(const Duration(milliseconds: 900), () {
      if (addA) controller.flipped.remove(a);
      if (addB) controller.flipped.remove(b);
      controller.allowFlip = true;
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final bestText =
        controller.bestSeconds >= 0 ? _fmt(controller.bestSeconds) : '--:--';
    final cols = controller.columns();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Juego de Memoria'),
        actions: [
          IconButton(
              icon: const Icon(Icons.emoji_events_rounded),
              tooltip: 'Récords',
              onPressed: _showLeaderboard),
          IconButton(
            icon: Icon(
                _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
            tooltip: _muted ? 'Activar sonido' : 'Silenciar',
            onPressed: () => setState(() => _muted = !_muted),
          ),
          IconButton(
              icon: const Icon(Icons.help_outline_rounded),
              tooltip: 'Ayuda',
              onPressed: _showHelp),
          IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Reiniciar',
              onPressed: () async {
                await controller.resetForLevel();
                setState(() {});
              }),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            MemoryStatusBar(
              seconds: controller.seconds,
              moves: controller.moves,
              hints: controller.hints,
              bestText: bestText,
              onHint: _useHint,
            ),
            const SizedBox(height: 12),
            Text('Nivel ${controller.level}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                itemCount: controller.cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (_, i) => MemoryCardWidget(
                  card: controller.cards[i],
                  flipped: controller.preview ||
                      controller.flipped.contains(i) ||
                      controller.matched.contains(i),
                  onTap: () => _onCardTap(i),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
