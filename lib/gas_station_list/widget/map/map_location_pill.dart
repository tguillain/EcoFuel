import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/gas_station_list/widget/travel_time_button.dart';
import 'package:ecofuel/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Rappelle où porte la recherche et permet d'en changer. Le point bleu
/// reprend celui de l'utilisateur sur la carte ; une épingle le remplace
/// autour d'un lieu cherché, qu'une croix permet d'abandonner.
class MapLocationPill extends StatelessWidget {
  const MapLocationPill({
    super.key,
    required this.travelTime,
    required this.onTap,
    this.placeName,
    this.onCleared,
  });

  static const double _radius = 16;
  static const double _dotSize = 7;

  final TravelTime travelTime;
  final String? placeName;
  final VoidCallback onTap;
  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) {
    final String? placeName = this.placeName;
    final BorderRadius borderRadius = BorderRadius.circular(_radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [TravelTimeButton.floatingShadow],
      ),
      child: Material(
        color: context.colors.surface,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              15,
              13,
              onCleared == null ? 15 : 4,
              13,
            ),
            child: Row(
              spacing: 9,
              children: [
                if (placeName == null)
                  Container(
                    width: _dotSize,
                    height: _dotSize,
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  Icon(Icons.place, size: 16, color: context.colors.primary),
                Expanded(
                  child: Text(
                    placeName == null
                        ? 'Autour de moi · ${travelTime.label}'
                        : '$placeName · ${travelTime.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                  ),
                ),
                if (onCleared != null)
                  IconButton(
                    onPressed: onCleared,
                    tooltip: 'Revenir à ma position',
                    icon: const Icon(Icons.close, size: 18),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 32,
                      height: 24,
                    ),
                  )
                else
                  Icon(
                    Icons.search,
                    size: 18,
                    color: context.colors.onSurfaceMuted,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
