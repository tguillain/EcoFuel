import 'package:ecofuel/gas_station_list/enum/travel_time.dart';

/// Centralise les niveaux de zoom de la carte, pour qu'elle montre à peu près
/// toute la zone atteignable dans le temps de route choisi.
abstract final class MapZoom {
  static double forTravelTime(TravelTime travelTime) => switch (travelTime) {
    TravelTime.tenMinutes => 12.8,
    TravelTime.fifteenMinutes => 11.8,
    TravelTime.twentyMinutes => 11.2,
    TravelTime.thirtyMinutes => 10.2,
  };
}
