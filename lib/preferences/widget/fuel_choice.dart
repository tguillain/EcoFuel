import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Choix d'un ou deux carburants, dans l'ordre où on les touche : le premier
/// est le préféré.
class FuelChoice extends StatelessWidget {
  const FuelChoice({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const int maxFuels = 2;

  final List<FuelType> selected;
  final ValueChanged<List<FuelType>> onChanged;

  /// Un troisième carburant remplace le second plutôt que d'être refusé.
  void _toggle(FuelType fuel) {
    if (selected.contains(fuel)) {
      onChanged([
        for (final other in selected)
          if (other != fuel) other,
      ]);

      return;
    }

    onChanged([...selected.take(maxFuels - 1), fuel]);
  }

  String _labelOf(FuelType fuel) {
    final int rank = selected.indexOf(fuel);

    return rank < 0 ? fuel.label : '${rank + 1} · ${fuel.label}';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final fuel in FuelType.values)
          FilterChip(
            label: Text(_labelOf(fuel)),
            selected: selected.contains(fuel),
            onSelected: (_) => _toggle(fuel),
            showCheckmark: false,
            selectedColor: context.colors.selected,
            backgroundColor: context.colors.surfaceMuted,
            side: BorderSide.none,
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected.contains(fuel)
                  ? context.colors.onSelected
                  : context.colors.onSurfaceSubtle,
            ),
          ),
      ],
    );
  }
}
