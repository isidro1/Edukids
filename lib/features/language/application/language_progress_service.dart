import 'package:shared_preferences/shared_preferences.dart';

class LanguageProgressService {
  LanguageProgressService._();
  static final LanguageProgressService instance = LanguageProgressService._();

  SharedPreferences? _prefs;

  Future<void> ensureReady() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  String _key(String module, String entry) => '$module::$entry';

  Future<int> increment(String module, String entry) async {
    await ensureReady();
    final key = _key(module, entry);
    final next = (_prefs!.getInt(key) ?? 0) + 1;
    await _prefs!.setInt(key, next);
    return next;
  }

  int moduleTotal(String module) {
    if (_prefs == null) return 0;
    final prefix = '$module::';
    return _prefs!
        .getKeys()
        .where((k) => k.startsWith(prefix))
        .fold<int>(0, (sum, k) => sum + (_prefs!.getInt(k) ?? 0));
  }
}
