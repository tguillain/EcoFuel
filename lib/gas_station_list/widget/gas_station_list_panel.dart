import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/enum/gas_station_sort_criterion.dart';
import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/model/brand_filter.dart';
import 'package:ecofuel/gas_station_list/widget/gas_station_filter_bar.dart';
import 'package:ecofuel/gas_station_list/widget/gas_station_list_header.dart';
import 'package:ecofuel/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Panneau blanc en tête de l'écran : lieu, compteur et temps de route, puis carburant,
/// tri et marque.
class GasStationListPanel extends StatelessWidget {
  const GasStationListPanel({
    super.key,
    required this.title,
    required this.selectedTravelTime,
    required this.onTravelTimeChanged,
    required this.sortCriterion,
    required this.selectedFuel,
    required this.onSortChanged,
    required this.onFuelChanged,
    required this.brands,
    required this.onBrandChanged,
    this.selectedBrand,
    this.placeName,
    this.onPlaceTap,
  });

  /// Métriques de l'artboard « Liste seule · cartes + filtres » : le panneau
  /// d'en-tête est blanc sur le fond de l'écran.
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(20, 18, 20, 14);
  static const double _gap = 14;

  final String title;
  final TravelTime selectedTravelTime;
  final ValueChanged<TravelTime> onTravelTimeChanged;
  final GasStationSortCriterion sortCriterion;
  final FuelType selectedFuel;
  final ValueChanged<GasStationSortCriterion> onSortChanged;
  final ValueChanged<FuelType> onFuelChanged;
  final List<BrandCount> brands;
  final String? selectedBrand;
  final ValueChanged<String?> onBrandChanged;
  final String? placeName;
  final VoidCallback? onPlaceTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.colors.surface,
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [
          GasStationListHeader(
            title: title,
            selectedTravelTime: selectedTravelTime,
            onTravelTimeChanged: onTravelTimeChanged,
            placeName: placeName,
            onPlaceTap: onPlaceTap,
          ),
          GasStationFilterBar(
            sortCriterion: sortCriterion,
            selectedFuel: selectedFuel,
            onSortChanged: onSortChanged,
            onFuelChanged: onFuelChanged,
            brands: brands,
            selectedBrand: selectedBrand,
            onBrandChanged: onBrandChanged,
          ),
        ],
      ),
    );
  }
}
