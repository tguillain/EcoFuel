import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/place_search/model/search_place.dart';

/// Recherche validée dans le panneau : où, à combien de minutes, pour quel
/// carburant.
class StationSearch {
  const StationSearch({
    required this.place,
    required this.travelTime,
    required this.fuel,
  });

  /// `null` autour de la position de l'utilisateur.
  final SearchPlace? place;

  final TravelTime travelTime;
  final FuelType fuel;
}
