import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../memory/domain/memory_record.dart';
import '../../memory/domain/memory_best.dart';

class MemoryGameStorage {
  String _topKey(int level) => 'memory_top_$level';
  String _bestTimeKey(int level) => 'memory_best_time_$level';
  String _bestNameKey(int level) => 'memory_best_name_$level';
  static const _globalNick = 'memory_last_nick';

  Future<MemoryBest> loadBest(int level) async {
    final prefs = await SharedPreferences.getInstance();
    final sec = prefs.getInt(_bestTimeKey(level)) ?? -1;
    final name = prefs.getString(_bestNameKey(level)) ?? '';
    return MemoryBest(seconds: sec, name: name);
  }

  Future<void> saveBest(int level, int seconds, String? name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestTimeKey(level), seconds);
    if (name != null && name.isNotEmpty) {
      await prefs.setString(_bestNameKey(level), name);
      await prefs.setString(_globalNick, name);
    }
  }

  Future<String> loadGlobalNick() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_globalNick) ?? '';
  }

  Future<List<MemoryRecord>> loadTop(int level) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_topKey(level));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = (json.decode(raw) as List)
          .map((e) => MemoryRecord.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.seconds.compareTo(b.seconds));
      return list.take(5).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTop(int level, List<MemoryRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    records.sort((a, b) => a.seconds.compareTo(b.seconds));
    await prefs.setString(
      _topKey(level),
      json.encode(records.take(5).map((e) => e.toJson()).toList()),
    );
  }
}
