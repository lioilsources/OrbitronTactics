import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the review prompt state of `ol1n_liveops` in SharedPreferences.
/// The package prefixes every key with `liveops_`.
class PrefsLiveOpsStore implements LiveOpsStore {
  PrefsLiveOpsStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
