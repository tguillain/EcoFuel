import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/model/opening_hours.dart';

class GasStation {
  const GasStation({
    required this.id,
    required this.address,
    required this.city,
    required this.pricesByFuel,
    required this.distanceInKm,
    required this.latitude,
    required this.longitude,
    required this.isOpen24h,
    required this.closingTime,
    required this.isClosed,
    this.brand,
    this.postalCode,
    this.priceUpdatedAtByFuel = const {},
    this.services = const [],
    this.outOfStockFuels = const {},
  });

  final String id;
  final String address;
  final String city;
  final String? postalCode;
  final Map<FuelType, double?> pricesByFuel;

  /// Date du dernier relevé de chaque prix, pour dire sur la fiche de la
  /// station si le prix affiché est frais.
  final Map<FuelType, DateTime?> priceUpdatedAtByFuel;

  /// Services déclarés par la station, dans les libellés de l'État
  /// (« Station de gonflage », « Lavage automatique »…).
  final List<String> services;
  final double distanceInKm;

  /// Position de la station. Requise : la carte, le calcul d'itinéraire et le
  /// regroupement des points de distribution en dépendent tous.
  final double latitude;
  final double longitude;

  /// Automate accessible 24h/24 : la station n'a alors pas d'horaire de fermeture.
  final bool isOpen24h;

  /// Heure de fermeture du jour, formatée pour l'affichage (ex. `20h30`).
  /// `null` si l'horaire est inconnu ou si la station est déjà fermée.
  final String? closingTime;

  final bool isClosed;

  /// Enseigne (Total, Intermarché…), absente du fichier de l'État : elle vient
  /// d'une source tierce et peut ne pas être connue.
  final String? brand;

  /// Carburants que la station vend d'habitude, mais n'a plus en ce moment.
  /// L'État n'en publie alors plus le prix.
  final Set<FuelType> outOfStockFuels;

  double? priceFor(FuelType fuel) => pricesByFuel[fuel];

  bool isOutOfStock(FuelType fuel) => outOfStockFuels.contains(fuel);

  DateTime? priceUpdatedAtFor(FuelType fuel) => priceUpdatedAtByFuel[fuel];

  /// L'enseigne ne peut être résolue qu'une fois la position connue, donc
  /// après la construction : ce copieur évite de relire le JSON.
  GasStation withBrand(String? brand) => GasStation(
    id: id,
    address: address,
    city: city,
    pricesByFuel: pricesByFuel,
    distanceInKm: distanceInKm,
    latitude: latitude,
    longitude: longitude,
    isOpen24h: isOpen24h,
    closingTime: closingTime,
    isClosed: isClosed,
    brand: brand,
    postalCode: postalCode,
    priceUpdatedAtByFuel: priceUpdatedAtByFuel,
    services: services,
    outOfStockFuels: outOfStockFuels,
  );

  /// `null` quand la géométrie manque : mieux vaut écarter la station que lui
  /// inventer une position, qui la placerait au large du golfe de Guinée.
  ///
  /// [now] n'existe que pour rendre l'interprétation des horaires testable ;
  /// en production l'heure courante suffit.
  static GasStation? fromJson(Map<String, dynamic> json, {DateTime? now}) {
    final coordinates = _coordinatesOf(json);

    if (coordinates == null) {
      return null;
    }

    final address = json['adresse']?.toString() ?? 'Adresse inconnue';
    final city = json['ville']?.toString() ?? 'Ville inconnue';
    final openingHours = OpeningHours.fromJson(json, now ?? DateTime.now());

    return GasStation(
      id: json['id']?.toString() ?? '$address-$city',
      address: address,
      city: city,
      distanceInKm: (_toDouble(json['distance_m']) ?? 0) / 1000,
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
      isOpen24h: openingHours.isOpen24h,
      closingTime: openingHours.closingTime,
      isClosed: openingHours.isClosed,
      postalCode: json['cp']?.toString(),
      pricesByFuel: {
        for (final fuel in FuelType.values)
          fuel: _toDouble(json[fuel.priceJsonKey]),
      },
      priceUpdatedAtByFuel: {
        for (final fuel in FuelType.values)
          fuel: DateTime.tryParse(
            json[fuel.updatedAtJsonKey]?.toString() ?? '',
          ),
      },
      services: [
        if (json['services_service'] is List)
          for (final service in json['services_service'] as List)
            service.toString(),
      ],
      outOfStockFuels: _outOfStockFuelsOf(json),
    );
  }

  /// L'API liste les ruptures dans un seul texte, « SP95;E85 ».
  static Set<FuelType> _outOfStockFuelsOf(Map<String, dynamic> json) {
    final labels =
        json['carburants_rupture_temporaire']?.toString().split(';') ??
        const <String>[];

    return {
      for (final fuel in FuelType.values)
        if (labels.any((label) => label.trim() == fuel.label)) fuel,
    };
  }

  /// L'API expose `geom` sous forme d'objet `{lat, lon}` ; la forme GeoJSON
  /// `{coordinates: [lon, lat]}` est acceptée au cas où elle réapparaîtrait.
  static ({double latitude, double longitude})? _coordinatesOf(
    Map<String, dynamic> json,
  ) {
    final geom = json['geom'];

    if (geom is! Map) {
      return null;
    }

    final latitude = _toDouble(geom['lat']);
    final longitude = _toDouble(geom['lon']);

    if (latitude != null && longitude != null) {
      return (latitude: latitude, longitude: longitude);
    }

    final coordinates = geom['coordinates'];

    if (coordinates is List && coordinates.length >= 2) {
      final geoJsonLongitude = _toDouble(coordinates[0]);
      final geoJsonLatitude = _toDouble(coordinates[1]);

      if (geoJsonLatitude != null && geoJsonLongitude != null) {
        return (latitude: geoJsonLatitude, longitude: geoJsonLongitude);
      }
    }

    return null;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString().replaceAll(',', '.'));
  }
}
