import 'dart:convert';
import 'dart:math';

import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/model/gas_station.dart';
import 'package:ecofuel/gas_station_list/model/reachable_area.dart';
import 'package:ecofuel/gas_station_list/service/reachable_area_source.dart';
import 'package:ecofuel/gas_station_list/service/station_brand_directory.dart';
import 'package:ecofuel/gas_station_list/service/user_locator.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GasStationService {
  /// Les dépendances n'existent que pour être remplaçables : un
  /// [FixedUserLocator] fige la position, et sans source d'enseignes les
  /// stations s'affichent par leur adresse. L'application branche le relevé
  /// embarqué, [AssetStationBrandDirectory], et [IgnReachableAreaSource].
  const GasStationService([
    this._locator = const GeolocatorUserLocator(),
    this._brands = const EmptyStationBrandDirectory(),
    this._areas = const UnknownReachableArea(),
  ]);

  final UserLocator _locator;
  final StationBrandDirectory _brands;
  final ReachableAreaSource _areas;

  static const String _baseUrl =
      'https://data.economie.gouv.fr/api/explore/v2.1/'
      'catalog/datasets/'
      'prix-des-carburants-en-france-flux-instantane-v2/'
      'records';

  /// Le plus que l'API accepte de renvoyer en une fois.
  static const int _pageSize = 100;

  /// Garde-fou : mille stations couvrent trente minutes autour de Paris.
  static const int _maxPages = 10;

  /// Les favoris peuvent être n'importe où : leurs enseignes se cherchent loin.
  static const double _favoriteBrandReachInKm = 50;

  Future<UserCoordinates> currentCoordinates() {
    return _locator.currentCoordinates();
  }

  /// Les stations à moins de [travelTime] de route, la plus proche d'abord.
  ///
  /// [coordinates] permet à la carte de chercher ailleurs qu'à la position de
  /// l'utilisateur ; sans lui, le GPS fait foi.
  Future<List<GasStation>> fetchNearbyStations({
    required TravelTime travelTime,
    UserCoordinates? coordinates,
  }) async {
    final center = coordinates ?? await _locator.currentCoordinates();
    final ReachableArea? area = await _areaAround(center, travelTime);
    final double reachInKm = area?.reachInKm ?? travelTime.estimatedReachInKm;

    final List<dynamic> items = await _fetchAllAround(center, reachInKm);
    final brands = await _brandsAround(center, reachInKm);

    // `nonNulls` écarte les enregistrements sans géométrie, que le modèle
    // refuse de construire plutôt que de leur inventer une position.
    return items
        .map((item) => _toGasStation(item as Map<String, dynamic>, brands))
        .nonNulls
        .where(
          (station) =>
              area == null ||
              area.contains(
                latitude: station.latitude,
                longitude: station.longitude,
              ),
        )
        .toList();
  }

  /// Sans zone atteignable, mieux vaut des stations à une distance approchée
  /// que pas de prix du tout.
  Future<ReachableArea?> _areaAround(
    UserCoordinates center,
    TravelTime travelTime,
  ) async {
    try {
      return await _areas.around(center, travelTime);
    } catch (error) {
      debugPrint('Zone atteignable indisponible : $error');

      return null;
    }
  }

  /// Toutes les stations de la zone : une seule page en oublierait, et avec
  /// elles peut-être la moins chère.
  Future<List<dynamic>> _fetchAllAround(
    UserCoordinates center,
    double reachInKm,
  ) async {
    final _StationPage first = await _fetchPage(
      _buildUri(center: center, reachInKm: reachInKm, offset: 0),
    );
    final int pages = min((first.total / _pageSize).ceil(), _maxPages);

    final List<_StationPage> others = await Future.wait([
      for (int page = 1; page < pages; page++)
        _fetchPage(
          _buildUri(
            center: center,
            reachInKm: reachInKm,
            offset: page * _pageSize,
          ),
        ),
    ]);

    return [...first.items, for (final page in others) ...page.items];
  }

  static Future<_StationPage> _fetchPage(Uri uri) async {
    final http.Response response = await http.get(uri);

    if (response.statusCode != 200) {
      debugPrint(response.body);

      throw Exception('Erreur API : ${response.statusCode}');
    }

    final Map<String, dynamic> body = jsonDecode(response.body);

    return (
      items: body['results'] as List<dynamic>? ?? const [],
      total: (body['total_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Les stations [ids], où qu'elles soient : l'écran des favoris montre leur
  /// prix même hors de la zone de recherche. Les distances partent de [from].
  Future<List<GasStation>> fetchStationsByIds(
    Set<String> ids, {
    required UserCoordinates from,
  }) async {
    // Les identifiants de l'État sont numériques : n'en laisser passer
    // aucun autre empêche de détourner la requête.
    final List<String> numericIds = ids
        .where((id) => RegExp(r'^\d+$').hasMatch(id))
        .toList();

    if (numericIds.isEmpty) {
      return const [];
    }

    final point = "geom'POINT(${from.longitude} ${from.latitude})'";
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'where': 'id in (${numericIds.join(',')})',
        'select': '*, distance(geom,$point) as distance_m',
        'limit': '$_pageSize',
      },
    );

    final _StationPage page = await _fetchPage(uri);
    final brands = await _brandsAround(from, _favoriteBrandReachInKm);

    return page.items
        .map((item) => _toGasStation(item as Map<String, dynamic>, brands))
        .nonNulls
        .toList();
  }

  /// L'enseigne est un enrichissement : son indisponibilité ne doit jamais
  /// priver l'utilisateur des prix, les stations retombent alors sur leur
  /// adresse.
  Future<List<BrandedLocation>> _brandsAround(
    UserCoordinates coordinates,
    double reachInKm,
  ) async {
    try {
      return await _brands.brandsAround(
        center: coordinates,
        reachInKm: reachInKm,
      );
    } catch (error) {
      debugReportBrandFailure(error);

      return const [];
    }
  }

  static GasStation? _toGasStation(
    Map<String, dynamic> item,
    List<BrandedLocation> brands,
  ) {
    final station = GasStation.fromJson(item);

    if (station == null) {
      return null;
    }

    return station.withBrand(
      BrandMatcher.nearestBrand(
        brands,
        latitude: station.latitude,
        longitude: station.longitude,
      ),
    );
  }

  Uri _buildUri({
    required UserCoordinates center,
    required double reachInKm,
    required int offset,
  }) {
    final point = "geom'POINT(${center.longitude} ${center.latitude})'";

    return Uri.parse(_baseUrl).replace(
      queryParameters: {
        'where': 'within_distance(geom,$point,${reachInKm.ceil()}km)',
        'select': '*, distance(geom,$point) as distance_m',
        // Sans ordre fixe, deux pages pourraient se recouvrir.
        'order_by': 'distance(geom,$point), id',
        'limit': '$_pageSize',
        'offset': '$offset',
      },
    );
  }
}

typedef _StationPage = ({List<dynamic> items, int total});
