import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class AudioService {
  AudioService._();
  static final instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();
  bool _muted = false;
  final Map<String, String> _extCache = {};

  void setMuted(bool v) => _muted = v;
  bool get isMuted => _muted;

  Future<void> play(String baseName) async {
    if (_muted) return;
    try {
      final ext = await _resolveExtension(baseName);
      if (ext == null) return;
      await _player.play(AssetSource('sounds/$baseName.$ext'));
    } catch (_) {}
  }

  Future<String?> _resolveExtension(String base) async {
    if (_extCache.containsKey(base)) return _extCache[base];
    for (final e in ['mp3', 'wav']) {
      try {
        await rootBundle.load('assets/sounds/$base.$e');
        _extCache[base] = e;
        return e;
      } catch (_) {}
    }
    _extCache[base] = '';
    return null;
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
