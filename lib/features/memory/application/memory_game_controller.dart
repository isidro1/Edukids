import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart'; // <-- agregado
import '../../memory/domain/memory_card.dart';
import '../../memory/domain/memory_record.dart';
import '../../memory/infrastructure/memory_game_storage.dart';
import '../../memory/domain/memory_best.dart';

class MemoryGameController {
  final storage = MemoryGameStorage();
  static const int maxLevel = 3;

  int level = 1;
  int moves = 0;
  int seconds = 0;
  int hints = 3;
  int bestSeconds = -1;
  String bestName = '';
  String globalNick = '';
  bool preview = true;
  bool timerRunning = false;
  Timer? _timer;

  final List<MemoryCard> cards = [];
  final List<int> flipped = [];
  final Set<int> matched = {};
  bool allowFlip = false;

  VoidCallback? _listener; // nuevo

  void attachListener(VoidCallback l) {
    _listener = l;
  }

  void _notify() {
    _listener?.call();
  }

  Future<void> init() async {
    await _loadMeta();
    _generateCards();
    _startPreview();
  }

  Future<void> nextLevel() async {
    level = (level + 1).clamp(1, maxLevel);
    await resetForLevel();
  }

  Future<void> resetForLevel() async {
    moves = 0;
    seconds = 0;
    hints = 3;
    matched.clear();
    flipped.clear();
    allowFlip = false;
    preview = true;
    _stopTimer();
    await _loadMeta();
    _generateCards();
    _startPreview();
  }

  Future<void> _loadMeta() async {
    final best = await storage.loadBest(level);
    bestSeconds = best.seconds;
    bestName = best.name;
    globalNick = await storage.loadGlobalNick();
  }

  int _pairsForLevel(int lvl) {
    const map = [8, 10, 12];
    return map[(lvl - 1).clamp(0, map.length - 1)];
  }

  List<String> _emojiPool(int pairs) {
    const all = [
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
    return all.take(pairs).toList();
  }

  void _generateCards() {
    cards.clear();
    final pairs = _pairsForLevel(level);
    final pool = _emojiPool(pairs);
    final tmp = <MemoryCard>[];
    for (int i = 0; i < pool.length; i++) {
      tmp.add(MemoryCard(id: i + 1, emoji: pool[i]));
      tmp.add(MemoryCard(id: i + 1, emoji: pool[i]));
    }
    tmp.shuffle(Random());
    cards.addAll(tmp);
    _notify(); // mostrar cartas inmediatamente en preview
  }

  void _startPreview() {
    Timer(previewDuration(), () {
      preview = false;
      allowFlip = true;
      _notify(); // actualizar UI al terminar preview
    });
  }

  Duration previewDuration() {
    if (level == 1) return const Duration(milliseconds: 1500);
    if (level == 2) return const Duration(seconds: 2);
    return const Duration(seconds: 3);
  }

  void _startTimerIfNeeded() {
    if (timerRunning) return;
    timerRunning = true;
    seconds = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      seconds++;
      _notify(); // refrescar contador cada segundo
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    timerRunning = false;
  }

  bool? tapCard(int index) {
    if (!allowFlip || preview) return null;
    if (flipped.contains(index) || matched.contains(index)) return null;
    if (!timerRunning) _startTimerIfNeeded();
    flipped.add(index);
    _notify(); // primer volteo
    if (flipped.length == 2) {
      allowFlip = false;
      moves++;
      final a = flipped[0];
      final b = flipped[1];
      if (cards[a].id == cards[b].id) {
        matched.addAll(flipped);
        flipped.clear();
        allowFlip = true;
        if (matched.length == cards.length) _stopTimer();
        _notify(); // match
        return true;
      } else {
        Timer(const Duration(seconds: 1), () {
          flipped.clear();
          allowFlip = true;
          _notify(); // fin de animación mismatch
        });
        return false;
      }
    }
    return null;
  }

  bool isFinished() => matched.length == cards.length;

  Future<String> saveIfBest(String chosenNick) async {
    final isBest = bestSeconds == -1 || seconds < bestSeconds;
    if (isBest) {
      final nick = chosenNick.trim();
      await storage.saveBest(level, seconds, nick.isNotEmpty ? nick : null);
      bestSeconds = seconds;
      bestName = nick;
      globalNick = nick;
      return nick;
    }
    return '';
  }

  Future<void> saveTop(String nick) async {
    final list = await storage.loadTop(level);
    final qualifies = list.length < 5 || seconds < list.last.seconds;
    if (!qualifies) return;
    list.add(MemoryRecord(
      seconds: seconds,
      name: nick,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    await storage.saveTop(level, list);
  }

  int columns() {
    final total = cards.length;
    final root = sqrt(total);
    return max(4, root.ceil());
  }
}
