import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/model/gas_station.dart';
import 'package:ecofuel/preferences/model/user_preferences.dart';
import 'package:ecofuel/preferences/service/user_preferences_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../gas_station_list/fake_gas_station_service.dart';

GasStation _station({Set<FuelType> outOfStock = const {}}) => GasStation(
  id: '1',
  address: '1 rue de la Paix',
  city: 'Nantes',
  pricesByFuel: {
    FuelType.diesel: 1.834,
    if (!outOfStock.contains(FuelType.sp98)) FuelType.sp98: 1.999,
  },
  outOfStockFuels: outOfStock,
  distanceInKm: 2,
  latitude: 47.2184,
  longitude: -1.5536,
  isOpen24h: false,
  closingTime: null,
  isClosed: false,
);

void main() {
  testWidgets('demande les réglages à la première ouverture seulement', (
    tester,
  ) async {
    final service = FakeGasStationService(stations: [_station()]);
    final store = InMemoryUserPreferencesStore(null);

    await pumpGasStationListPage(tester, service, preferencesStore: store);
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue sur EcoFuel'), findsOneWidget);
    expect(service.callCount, 0, reason: 'pas de GPS avant les réglages');

    final submit = find.widgetWithText(FilledButton, 'Voir les stations');
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await tester.tap(find.text('Gazole'));
    await tester.pump();
    await tester.tap(find.text('E85'));
    await tester.pump();
    // Un troisième remplace le second.
    await tester.tap(find.text('SP98'));
    await tester.pump();
    expect(find.text('1 · Gazole'), findsOneWidget);
    expect(find.text('2 · SP98'), findsOneWidget);
    expect(find.text('E85'), findsOneWidget);

    await tester.tap(find.text('30 min'));
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(store.saved!.fuel, FuelType.diesel);
    expect(store.saved!.secondFuel, FuelType.sp98);
    expect(service.lastTravelTime, TravelTime.thirtyMinutes);
    expect(find.textContaining('1,834'), findsWidgets);
    expect(find.text('SP98 1,999 €'), findsOneWidget);

    // Le lancement suivant ouvre directement la carte.
    await tester.pumpWidget(const SizedBox());
    await pumpGasStationListPage(tester, service, preferencesStore: store);
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue sur EcoFuel'), findsNothing);
    expect(find.text('Autour de moi · 30 min'), findsOneWidget);
  });

  testWidgets('signale la rupture du second carburant', (tester) async {
    await pumpGasStationListPage(
      tester,
      FakeGasStationService(
        stations: [
          _station(outOfStock: {FuelType.sp98}),
        ],
      ),
      preferencesStore: InMemoryUserPreferencesStore(
        const UserPreferences(
          fuel: FuelType.diesel,
          secondFuel: FuelType.sp98,
          travelTime: TravelTime.tenMinutes,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SP98 en rupture'), findsOneWidget);
  });

  testWidgets('change les réglages depuis la carte', (tester) async {
    final service = FakeGasStationService(stations: [_station()]);
    final store = InMemoryUserPreferencesStore(
      const UserPreferences(
        fuel: FuelType.diesel,
        travelTime: TravelTime.tenMinutes,
      ),
    );

    await pumpGasStationListPage(tester, service, preferencesStore: store);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mes réglages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20 min'));
    await tester.pump();
    await tester.tap(find.text('Voir les stations'));
    await tester.pumpAndSettle();

    expect(store.saved!.travelTime, TravelTime.twentyMinutes);
    expect(store.saved!.fuel, FuelType.diesel);
    expect(service.lastTravelTime, TravelTime.twentyMinutes);
  });

  test('garde les réglages sur l\'appareil', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final store = DeviceUserPreferencesStore(SharedPreferencesAsync());

    expect(await store.load(), isNull);

    await store.save(
      const UserPreferences(
        fuel: FuelType.e85,
        secondFuel: FuelType.e10,
        travelTime: TravelTime.twentyMinutes,
      ),
    );
    expect((await store.load())!.secondFuel, FuelType.e10);

    await store.save(
      const UserPreferences(
        fuel: FuelType.e85,
        travelTime: TravelTime.twentyMinutes,
      ),
    );
    final reloaded = await store.load();
    expect(reloaded!.fuel, FuelType.e85);
    expect(reloaded.secondFuel, isNull);
    expect(reloaded.travelTime, TravelTime.twentyMinutes);
  });
}
