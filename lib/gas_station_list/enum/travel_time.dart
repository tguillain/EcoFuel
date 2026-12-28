/// Temps de route maximum jusqu'à une station, hors embouteillages.
enum TravelTime {
  tenMinutes(10, mapStationLimit: 10),
  fifteenMinutes(15, mapStationLimit: 10),
  twentyMinutes(20, mapStationLimit: 15),
  thirtyMinutes(30, mapStationLimit: 20);

  const TravelTime(this.inMinutes, {required this.mapStationLimit});

  /// Vitesse à vol d'oiseau retenue quand la zone atteignable est inconnue :
  /// environ 35 km/h, un trajet mêlant ville et route.
  static const double _fallbackKmPerMinute = 0.6;

  final int inMinutes;

  /// Nombre de stations placées sur la carte : un trajet plus long couvre plus
  /// de communes et mérite plus de marqueurs, mais au-delà la carte devient
  /// illisible.
  final int mapStationLimit;

  String get label => '$inMinutes min';

  /// Portée approchée, à vol d'oiseau, faute de zone atteignable.
  double get estimatedReachInKm => inMinutes * _fallbackKmPerMinute;
}
