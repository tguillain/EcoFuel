import 'dart:convert';

import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/model/geo_distance.dart';
import 'package:ecofuel/gas_station_list/model/reachable_area.dart';
import 'package:ecofuel/gas_station_list/service/user_locator.dart';
import 'package:http/http.dart' as http;

/// Ce qu'on peut atteindre en voiture depuis un point, dans un temps donné.
abstract interface class ReachableAreaSource {
  /// `null` quand la zone est inconnue.
  Future<ReachableArea?> around(UserCoordinates center, TravelTime travelTime);
}

/// Aucune zone connue : la recherche retombe sur une distance approchée.
class UnknownReachableArea implements ReachableAreaSource {
  const UnknownReachableArea();

  @override
  Future<ReachableArea?> around(
    UserCoordinates center,
    TravelTime travelTime,
  ) async => null;
}

/// Isochrones de la Géoplateforme (IGN), gratuites et sans clé. Les temps ne
/// comptent pas les embouteillages.
class IgnReachableAreaSource implements ReachableAreaSource {
  static const String _url = 'https://data.geopf.fr/navigation/isochrone';

  static const Duration _timeout = Duration(seconds: 8);

  /// La liste se rafraîchit chaque minute : tant que l'utilisateur n'a pas
  /// vraiment bougé, la dernière zone reste bonne.
  static const double _toleranceInMeters = 300;

  ReachableArea? _last;
  TravelTime? _lastTravelTime;

  @override
  Future<ReachableArea?> around(
    UserCoordinates center,
    TravelTime travelTime,
  ) async {
    final ReachableArea? last = _last;

    if (last != null &&
        _lastTravelTime == travelTime &&
        _isNear(last.center, center)) {
      return last;
    }

    final Uri uri = Uri.parse(_url).replace(
      queryParameters: {
        'resource': 'bdtopo-valhalla',
        'point': '${center.longitude},${center.latitude}',
        'costType': 'time',
        'costValue': '${travelTime.inMinutes * 60}',
        'profile': 'car',
        'direction': 'departure',
        'geometryFormat': 'geojson',
      },
    );

    final http.Response response = await http.get(uri).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Erreur isochrone : ${response.statusCode}');
    }

    final ReachableArea area = ReachableArea(
      center: center,
      outline: _outlineOf(jsonDecode(response.body) as Map<String, dynamic>),
    );

    _last = area;
    _lastTravelTime = travelTime;

    return area;
  }

  static bool _isNear(UserCoordinates a, UserCoordinates b) =>
      GeoDistance.betweenInMeters(
        latitudeA: a.latitude,
        longitudeA: a.longitude,
        latitudeB: b.latitude,
        longitudeB: b.longitude,
      ) <=
      _toleranceInMeters;

  /// GeoJSON donne les points en longitude puis latitude.
  static List<UserCoordinates> _outlineOf(Map<String, dynamic> json) {
    final dynamic geometry = json['geometry'];

    if (geometry is! Map || geometry['type'] != 'Polygon') {
      throw const FormatException('Isochrone sans contour');
    }

    final List<dynamic> ring = (geometry['coordinates'] as List).first as List;

    if (ring.length < 3) {
      throw const FormatException('Contour d\'isochrone incomplet');
    }

    return [
      for (final point in ring)
        UserCoordinates(
          latitude: ((point as List)[1] as num).toDouble(),
          longitude: (point[0] as num).toDouble(),
        ),
    ];
  }
}
