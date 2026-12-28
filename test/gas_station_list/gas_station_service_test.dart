import 'dart:convert';

import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/service/gas_station_service.dart';
import 'package:ecofuel/gas_station_list/service/reachable_area_source.dart';
import 'package:ecofuel/gas_station_list/service/station_brand_directory.dart';
import 'package:ecofuel/gas_station_list/service/user_locator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Faux services : [total] stations alignées vers l'est, et une zone
/// atteignable carrée qui s'arrête à la longitude 4,95.
class _FakeWeb {
  _FakeWeb({required this.total, this.isochroneStatus = 200});

  final int total;
  final int isochroneStatus;
  final List<Uri> priceCalls = [];
  int isochroneCalls = 0;

  Future<http.Response> handle(http.Request request) async {
    final Map<String, String> query = request.url.queryParameters;

    if (request.url.host == 'data.geopf.fr') {
      isochroneCalls++;

      return http.Response(
        jsonEncode({
          'geometry': {
            'type': 'Polygon',
            'coordinates': [
              [
                [4.7, 45.7],
                [4.95, 45.7],
                [4.95, 45.8],
                [4.7, 45.8],
                [4.7, 45.7],
              ],
            ],
          },
        }),
        isochroneStatus,
      );
    }

    priceCalls.add(request.url);

    final int offset = int.parse(query['offset']!);
    final int limit = int.parse(query['limit']!);

    return http.Response(
      jsonEncode({
        'total_count': total,
        'results': [
          for (int i = offset; i < total && i < offset + limit; i++)
            {
              'id': i,
              'geom': {'lat': 45.75, 'lon': 4.84 + i * 0.001},
              'distance_m': i * 78,
              'gazole_prix': 1.9 - i * 0.001,
              'carburants_rupture_temporaire': 'SP95;E85',
            },
        ],
      }),
      200,
    );
  }
}

void main() {
  const lyon = UserCoordinates(latitude: 45.75, longitude: 4.84);

  GasStationService buildService() => GasStationService(
    const FixedUserLocator(lyon),
    const EmptyStationBrandDirectory(),
    IgnReachableAreaSource(),
  );

  Future<T> withWeb<T>(_FakeWeb web, Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient(web.handle));

  test('récupère toutes les pages et ne garde que l\'atteignable', () async {
    final web = _FakeWeb(total: 250);
    final stations = await withWeb(
      web,
      () => buildService().fetchNearbyStations(
        travelTime: TravelTime.thirtyMinutes,
      ),
    );

    expect(web.priceCalls.map((uri) => uri.queryParameters['offset']), [
      '0',
      '100',
      '200',
    ]);
    // De 4,84 à 4,95 : la station 109 est la dernière avant la limite, et la
    // moins chère se trouve sur la deuxième page.
    expect(stations.length, inInclusiveRange(110, 111));
    expect(stations.any((station) => station.id == '105'), isTrue);
    expect(stations.first.outOfStockFuels, {FuelType.sp95, FuelType.e85});
  });

  test('donne des prix même sans zone atteignable', () async {
    final web = _FakeWeb(total: 40, isochroneStatus: 503);
    final stations = await withWeb(
      web,
      () =>
          buildService().fetchNearbyStations(travelTime: TravelTime.tenMinutes),
    );

    expect(stations.length, 40);
    expect(web.priceCalls.single.queryParameters['where'], contains(',6km)'));
  });

  test('ne redemande pas la zone tant qu\'on n\'a pas bougé', () async {
    final web = _FakeWeb(total: 5);

    await withWeb(web, () async {
      final service = buildService();
      await service.fetchNearbyStations(travelTime: TravelTime.tenMinutes);
      await service.fetchNearbyStations(travelTime: TravelTime.tenMinutes);
      expect(web.isochroneCalls, 1);
      await service.fetchNearbyStations(travelTime: TravelTime.twentyMinutes);
      await service.fetchNearbyStations(
        travelTime: TravelTime.twentyMinutes,
        coordinates: const UserCoordinates(latitude: 45.76, longitude: 4.84),
      );
    });

    expect(web.isochroneCalls, 3);
  });
}
