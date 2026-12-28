import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/preferences/model/user_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Où les réglages sont gardés d'un lancement à l'autre.
abstract interface class UserPreferencesStore {
  /// `null` si rien n'a encore été réglé.
  Future<UserPreferences?> load();

  Future<void> save(UserPreferences preferences);
}

/// Clés des préférences de l'application. Renommer une valeur renomme la clé
/// stockée : les réglages déjà enregistrés seraient perdus.
enum _PreferenceKey { preferredFuel, secondFuel, travelTime }

/// Garde les réglages dans les préférences de l'appareil : rien n'est envoyé.
class DeviceUserPreferencesStore implements UserPreferencesStore {
  DeviceUserPreferencesStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<UserPreferences?> load() async {
    final FuelType? fuel = FuelType.values
        .asNameMap()[await _read(_PreferenceKey.preferredFuel)];
    final TravelTime? travelTime = TravelTime.values
        .asNameMap()[await _read(_PreferenceKey.travelTime)];

    if (fuel == null || travelTime == null) {
      return null;
    }

    return UserPreferences(
      fuel: fuel,
      secondFuel: FuelType.values
          .asNameMap()[await _read(_PreferenceKey.secondFuel)],
      travelTime: travelTime,
    );
  }

  @override
  Future<void> save(UserPreferences preferences) async {
    final FuelType? secondFuel = preferences.secondFuel;

    await _write(_PreferenceKey.preferredFuel, preferences.fuel);
    await _write(_PreferenceKey.travelTime, preferences.travelTime);

    if (secondFuel == null) {
      await _preferences.remove(_PreferenceKey.secondFuel.name);
    } else {
      await _write(_PreferenceKey.secondFuel, secondFuel);
    }
  }

  Future<String?> _read(_PreferenceKey key) => _preferences.getString(key.name);

  Future<void> _write(_PreferenceKey key, Enum value) =>
      _preferences.setString(key.name, value.name);
}
