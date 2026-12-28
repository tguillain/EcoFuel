import 'dart:math';

import 'package:ecofuel/gas_station_list/model/geo_distance.dart';
import 'package:ecofuel/gas_station_list/service/user_locator.dart';

/// Zone atteignable en voiture depuis [center] dans un temps donné.
class ReachableArea {
  const ReachableArea({required this.center, required this.outline});

  final UserCoordinates center;

  /// Contour de la zone, dans l'ordre.
  final List<UserCoordinates> outline;

  /// Distance à vol d'oiseau du point le plus lointain.
  double get reachInKm => outline
      .map(
        (point) =>
            GeoDistance.betweenInMeters(
              latitudeA: center.latitude,
              longitudeA: center.longitude,
              latitudeB: point.latitude,
              longitudeB: point.longitude,
            ) /
            1000,
      )
      .reduce(max);

  /// Un point est dans la zone quand une demi-droite qui en part coupe le
  /// contour un nombre impair de fois.
  bool contains({required double latitude, required double longitude}) {
    bool isInside = false;

    for (int i = 0, j = outline.length - 1; i < outline.length; j = i++) {
      final UserCoordinates a = outline[i];
      final UserCoordinates b = outline[j];

      if ((a.latitude > latitude) == (b.latitude > latitude)) {
        continue;
      }

      final double crossing =
          (b.longitude - a.longitude) *
              (latitude - a.latitude) /
              (b.latitude - a.latitude) +
          a.longitude;

      if (longitude < crossing) {
        isInside = !isInside;
      }
    }

    return isInside;
  }
}
