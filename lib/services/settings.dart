import 'package:shared_preferences/shared_preferences.dart';

/// Préférences d'affichage et de notification (aucune donnée de santé).
class Settings {
  Settings(this._prefs);

  final SharedPreferences _prefs;

  static Future<Settings> load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return Settings(prefs);
  }

  /// Relit les valeurs écrites par un autre isolat.
  Future<void> reload() => _prefs.reload();

  bool get accepted => _prefs.getBool('accepted') ?? false;
  set accepted(bool v) => _prefs.setBool('accepted', v);

  int? get profileId => _prefs.getInt('profile');
  set profileId(int? v) =>
      v == null ? _prefs.remove('profile') : _prefs.setInt('profile', v);

  double get textScale => _prefs.getDouble('textScale') ?? 1;
  set textScale(double v) => _prefs.setDouble('textScale', v);

  bool get sound => _prefs.getBool('sound') ?? true;
  set sound(bool v) => _prefs.setBool('sound', v);

  bool get vibration => _prefs.getBool('vibration') ?? true;
  set vibration(bool v) => _prefs.setBool('vibration', v);

  bool get hideNames => _prefs.getBool('hideNames') ?? false;
  set hideNames(bool v) => _prefs.setBool('hideNames', v);

  bool get biometrics => _prefs.getBool('biometrics') ?? false;
  set biometrics(bool v) => _prefs.setBool('biometrics', v);
}
