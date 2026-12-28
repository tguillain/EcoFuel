import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Bouton carré ouvrant le choix du temps de route maximum.
///
/// Sur la liste, il se fond dans le panneau blanc de l'en-tête ; sur la carte,
/// il flotte, blanc et ombré, comme les autres commandes de l'artboard
/// « Carte · cartes flottantes ».
class TravelTimeButton extends StatelessWidget {
  const TravelTimeButton({
    super.key,
    required this.selectedTravelTime,
    required this.onTravelTimeChanged,
    this.isFloating = false,
  });

  static const double _flatSize = 42;
  static const double _flatRadius = 12;
  static const double _floatingSize = 46;
  static const double _floatingRadius = 16;

  static const BoxShadow floatingShadow = BoxShadow(
    color: Color.fromRGBO(14, 18, 17, .3),
    offset: Offset(0, 6),
    blurRadius: 18,
    spreadRadius: -8,
  );

  final TravelTime selectedTravelTime;
  final ValueChanged<TravelTime> onTravelTimeChanged;
  final bool isFloating;

  @override
  Widget build(BuildContext context) {
    final double size = isFloating ? _floatingSize : _flatSize;

    return Semantics(
      button: true,
      label: 'Temps de route maximum : ${selectedTravelTime.label}',
      child: PopupMenuButton<TravelTime>(
        initialValue: selectedTravelTime,
        onSelected: onTravelTimeChanged,
        tooltip: 'Changer le temps de route',
        position: PopupMenuPosition.under,
        itemBuilder: (context) => [
          for (final travelTime in TravelTime.values)
            PopupMenuItem<TravelTime>(
              value: travelTime,
              child: Text(travelTime.label),
            ),
        ],
        // Le bouton dessine lui-même son fond : le rembourrage par défaut du
        // PopupMenuButton déborderait du carré.
        padding: EdgeInsets.zero,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isFloating
                ? context.colors.surface
                : context.colors.surfaceMuted,
            borderRadius: BorderRadius.circular(
              isFloating ? _floatingRadius : _flatRadius,
            ),
            boxShadow: isFloating ? const [floatingShadow] : null,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          // Le temps s'affiche en clair : une icône de cible se confondait
          // avec le recentrage de la carte.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              selectedTravelTime.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: context.colors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
