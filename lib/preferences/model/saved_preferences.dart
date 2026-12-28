import 'package:ecofuel/preferences/model/user_preferences.dart';
import 'package:ecofuel/preferences/service/user_preferences_store.dart';
import 'package:flutter/foundation.dart';

/// Les réglages en cours, et leur lecture à l'ouverture.
class SavedPreferences extends ChangeNotifier {
  SavedPreferences(this._store);

  final UserPreferencesStore _store;

  UserPreferences? _current;
  bool _isLoaded = false;

  /// `null` tant que l'utilisateur n'a jamais réglé l'application.
  UserPreferences? get current => _current;

  bool get isLoaded => _isLoaded;

  /// Des réglages illisibles se redemandent, comme à la première ouverture.
  Future<void> load() async {
    try {
      _current = await _store.load();
    } catch (error) {
      debugPrint('Réglages illisibles : $error');
    }

    _isLoaded = true;
    notifyListeners();
  }

  /// Un échec d'écriture n'empêche pas de s'en servir jusqu'à la fermeture.
  Future<void> save(UserPreferences preferences) async {
    _current = preferences;
    notifyListeners();

    try {
      await _store.save(preferences);
    } catch (error) {
      debugPrint('Réglages non enregistrés : $error');
    }
  }
}
