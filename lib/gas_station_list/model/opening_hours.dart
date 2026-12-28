/// Horaires du jour d'une station, lus dans le fichier de l'État.
class OpeningHours {
  const OpeningHours({
    required this.isOpen24h,
    required this.closingTime,
    required this.isClosed,
  });

  const OpeningHours.unknown()
    : isOpen24h = false,
      closingTime = null,
      isClosed = false;

  final bool isOpen24h;
  final String? closingTime;
  final bool isClosed;

  static const List<String> _dayNames = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  factory OpeningHours.fromJson(Map<String, dynamic> json, DateTime now) {
    final automate = json['horaires_automate_24_24']?.toString().toLowerCase();

    if (automate == 'oui') {
      return const OpeningHours(
        isOpen24h: true,
        closingTime: null,
        isClosed: false,
      );
    }

    final closingTime = _todayClosingTime(
      json['horaires_jour']?.toString(),
      now,
    );

    if (closingTime == null) {
      return const OpeningHours.unknown();
    }

    if (_isPast(closingTime, now)) {
      return const OpeningHours(
        isOpen24h: false,
        closingTime: null,
        isClosed: true,
      );
    }

    return OpeningHours(
      isOpen24h: false,
      closingTime:
          '${closingTime.hour}h'
          '${_twoDigits(closingTime.minute)}',
      isClosed: false,
    );
  }

  static ({int hour, int minute})? _todayClosingTime(
    String? dailyHours,
    DateTime now,
  ) {
    final hours = dailyHours?.trim();

    if (hours == null || hours.isEmpty) {
      return null;
    }

    final today = _dayNames[now.weekday - 1];

    for (final entry in hours.split(',')) {
      final text = entry.trim();

      if (!text.startsWith(today)) {
        continue;
      }

      final range = text.replaceFirst(today, '').trim().split('-');

      if (range.length != 2) {
        return null;
      }

      return _parseTime(range[1].trim());
    }

    return null;
  }

  static ({int hour, int minute})? _parseTime(String time) {
    final parts = time.split('.');

    if (parts.length != 2) {
      return null;
    }

    final hour = int.tryParse(parts[0]);

    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) {
      return null;
    }

    return (hour: hour, minute: minute);
  }

  static bool _isPast(({int hour, int minute}) time, DateTime now) {
    return now.isAfter(
      DateTime(now.year, now.month, now.day, time.hour, time.minute),
    );
  }

  static String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }
}
