import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/widget/gas_station_list_header.dart';
import 'package:ecofuel/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpHeader(
    WidgetTester tester, {
    String title = '12 stations',
    TravelTime selectedTravelTime = TravelTime.tenMinutes,
    ValueChanged<TravelTime>? onTravelTimeChanged,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: GasStationListHeader(
            title: title,
            selectedTravelTime: selectedTravelTime,
            onTravelTimeChanged: onTravelTimeChanged ?? (_) {},
          ),
        ),
      ),
    );
  }

  group('GasStationListHeader', () {
    testWidgets('affiche le titre et le temps de route courant', (
      tester,
    ) async {
      await pumpHeader(tester, selectedTravelTime: TravelTime.fifteenMinutes);

      expect(find.text('12 stations'), findsOneWidget);
      expect(find.text('AUTOUR DE MOI · 15 MIN'), findsOneWidget);
    });

    testWidgets('propose tous les temps et remonte le choix', (tester) async {
      TravelTime? selected;

      await pumpHeader(
        tester,
        onTravelTimeChanged: (value) => selected = value,
      );

      await tester.tap(find.byTooltip('Changer le temps de route'));
      await tester.pumpAndSettle();

      for (final travelTime in TravelTime.values) {
        expect(
          find.widgetWithText(PopupMenuItem<TravelTime>, travelTime.label),
          findsOneWidget,
          reason: 'temps « ${travelTime.label} » absent du menu',
        );
      }

      await tester.tap(
        find.widgetWithText(PopupMenuItem<TravelTime>, '20 min'),
      );
      await tester.pumpAndSettle();

      expect(selected, TravelTime.twentyMinutes);
    });
  });
}
