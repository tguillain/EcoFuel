import 'package:ecofuel/favorites/widget/favorite_star_button.dart';
import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/formatter/address_formatter.dart';
import 'package:ecofuel/gas_station_list/model/gas_station.dart';
import 'package:ecofuel/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GasStationCard extends StatelessWidget {
  const GasStationCard._({
    super.key,
    required this.station,
    required this.fuel,
    required this.isHighlighted,
    required this.showAddress,
    required this.pointCount,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.secondFuel,
  });

  factory GasStationCard.standard(
    GasStation station, {
    required FuelType fuel,
    Key? key,
    VoidCallback? onTap,
    bool showAddress = false,
    int pointCount = 1,
    bool isFavorite = false,
    VoidCallback? onFavoriteTap,
    FuelType? secondFuel,
  }) => GasStationCard._(
    key: key,
    station: station,
    fuel: fuel,
    isHighlighted: false,
    onTap: onTap,
    showAddress: showAddress,
    pointCount: pointCount,
    isFavorite: isFavorite,
    onFavoriteTap: onFavoriteTap,
    secondFuel: secondFuel,
  );

  factory GasStationCard.highlighted(
    GasStation station, {
    required FuelType fuel,
    Key? key,
    VoidCallback? onTap,
    bool showAddress = false,
    int pointCount = 1,
    bool isFavorite = false,
    VoidCallback? onFavoriteTap,
    FuelType? secondFuel,
  }) => GasStationCard._(
    key: key,
    station: station,
    fuel: fuel,
    isHighlighted: true,
    onTap: onTap,
    showAddress: showAddress,
    pointCount: pointCount,
    isFavorite: isFavorite,
    onFavoriteTap: onFavoriteTap,
    secondFuel: secondFuel,
  );

  /// Ce que la carte affichera en titre. Exposé pour que la liste puisse
  /// repérer deux stations qui se ressembleraient trop.
  static String titleFor(GasStation station) =>
      station.brand ?? AddressFormatter.format(station.address);

  static const double _radius = 22;
  static const double _padding = 18;
  static const double _gap = 12;

  static final NumberFormat _distanceFormat = NumberFormat('0.#', 'fr_FR');
  static final NumberFormat _priceFormat = NumberFormat('0.000', 'fr_FR');

  final GasStation station;
  final FuelType fuel;

  /// Second carburant de l'utilisateur, dont le prix suit en petit.
  final FuelType? secondFuel;

  final bool isHighlighted;
  final VoidCallback? onTap;

  /// Réaffiche l'adresse, que la liste demande quand deux stations de la même
  /// enseigne et de la même commune seraient autrement indiscernables.
  final bool showAddress;

  /// Nombre de points de distribution regroupés sur cette carte.
  final int pointCount;

  final bool isFavorite;

  /// Bascule la station dans les favoris ; sans lui, pas d'étoile.
  final VoidCallback? onFavoriteTap;

  /// L'enseigne fait un bien meilleur titre que l'adresse. À défaut, l'adresse
  /// est remise en forme : celle de l'API arrive en casse irrégulière.
  String get _title => titleFor(station);

  /// Le design réunit les informations secondaires sur une seule ligne,
  /// séparées par des points médians. L'adresse complète appartient à la fiche
  /// de la station, pas à la liste : la commune suffit à se situer, sauf
  /// quand elle ne suffit plus.
  String get _subtitle {
    final parts = [
      if (station.isOutOfStock(fuel)) '${fuel.label} en rupture',
      // Inutile quand l'adresse occupe déjà le titre, faute d'enseigne.
      if (showAddress && station.brand != null)
        AddressFormatter.format(station.address),
      station.city,
      if (pointCount > 1) '$pointCount points de distribution',
      '${_distanceFormat.format(station.distanceInKm)} km',
      if (station.isOpen24h)
        '24h/24'
      else if (station.closingTime != null)
        'ouvert jusqu\'à ${station.closingTime}'
      else if (station.isClosed)
        'fermé',
    ];

    return parts.join(' · ');
  }

  /// Rien si la station ne vend pas ce second carburant.
  String? get _secondPrice {
    final FuelType? secondFuel = this.secondFuel;

    if (secondFuel == null) {
      return null;
    }

    if (station.isOutOfStock(secondFuel)) {
      return '${secondFuel.label} en rupture';
    }

    final double? price = station.priceFor(secondFuel);

    return price == null
        ? null
        : '${secondFuel.label} ${_priceFormat.format(price)} €';
  }

  @override
  Widget build(BuildContext context) {
    final price = station.priceFor(fuel);
    final String? secondPrice = _secondPrice;
    final foreground = isHighlighted
        ? context.colors.onPrimary
        : context.colors.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: _gap),
      // Le DecoratedBox ne porte que l'ombre, aux décalages du design que
      // `Material.elevation` ne sait pas exprimer ; le Material peint le fond
      // et découpe l'ondulation de l'InkWell.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [
            isHighlighted
                ? const BoxShadow(
                    color: Color.fromRGBO(10, 132, 255, .9),
                    offset: Offset(0, 14),
                    blurRadius: 28,
                    spreadRadius: -16,
                  )
                : const BoxShadow(
                    color: Color.fromRGBO(14, 18, 17, .6),
                    offset: Offset(0, 8),
                    blurRadius: 20,
                    spreadRadius: -16,
                  ),
          ],
        ),
        child: Material(
          color: isHighlighted
              ? context.colors.primary
              : context.colors.surface,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(_padding),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        Text(
                          _title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: foreground,
                          ),
                        ),
                        Text(
                          _subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: isHighlighted
                                ? context.colors.onPrimary.withValues(
                                    alpha: .85,
                                  )
                                : context.colors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onFavoriteTap != null)
                        // Recalée sur le bord du prix : la cible dépasse
                        // l'étoile dessinée.
                        Transform.translate(
                          offset: const Offset(10, -6),
                          child: FavoriteStarButton(
                            isFavorite: isFavorite,
                            onPrimary: isHighlighted,
                            onPressed: onFavoriteTap!,
                          ),
                        ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: price != null
                                  ? _priceFormat.format(price)
                                  : '—',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 26 * -0.03,
                              ),
                            ),
                            const TextSpan(
                              text: ' €/L',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        style: TextStyle(color: foreground),
                      ),
                      if (secondPrice != null)
                        Text(
                          secondPrice,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isHighlighted
                                ? context.colors.onPrimary
                                : context.colors.onSurfaceSubtle,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
