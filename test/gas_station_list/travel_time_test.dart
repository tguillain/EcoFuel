import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'affiche plus de stations sur la carte quand le temps de route grandit',
    () {
      expect(TravelTime.tenMinutes.mapStationLimit, 10);
      expect(TravelTime.fifteenMinutes.mapStationLimit, 10);
      expect(TravelTime.twentyMinutes.mapStationLimit, 15);
      expect(TravelTime.thirtyMinutes.mapStationLimit, 20);
    },
  );
}
