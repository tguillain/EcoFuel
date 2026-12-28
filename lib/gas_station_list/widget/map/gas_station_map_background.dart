import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/model/gas_station.dart';
import 'package:ecofuel/gas_station_list/service/user_locator.dart';
import 'package:ecofuel/gas_station_list/widget/map/gas_station_map.dart';
import 'package:ecofuel/theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// La carte, en fond sous l'en-tête et la feuille des stations.
class GasStationMapBackground extends StatelessWidget {
  const GasStationMapBackground({
    super.key,
    required this.stations,
    required this.fuel,
    required this.travelTime,
    required this.coveredInsets,
    required this.framingInsets,
    this.userCoordinates,
    this.searchCenter,
    this.onFavoritesTap,
    this.onPreferencesTap,
  });

  final List<GasStation> stations;
  final FuelType fuel;
  final TravelTime travelTime;
  final ValueListenable<EdgeInsets> coveredInsets;
  final EdgeInsets framingInsets;
  final UserCoordinates? userCoordinates;
  final UserCoordinates? searchCenter;
  final VoidCallback? onFavoritesTap;
  final VoidCallback? onPreferencesTap;

  @override
  Widget build(BuildContext context) {
    final UserCoordinates? coordinates = userCoordinates;

    // Seul le premier chargement n'a pas encore de position : un échec
    // remplace tout l'écran par son message, et les suivants gardent la
    // dernière position connue.
    if (coordinates == null) {
      return ColoredBox(color: context.colors.surfaceMuted);
    }

    return GasStationMap(
      stations: stations,
      fuel: fuel,
      userCoordinates: coordinates,
      searchCenter: searchCenter,
      travelTime: travelTime,
      coveredInsets: coveredInsets,
      framingInsets: framingInsets,
      onFavoritesTap: onFavoritesTap,
      onPreferencesTap: onPreferencesTap,
    );
  }
}
