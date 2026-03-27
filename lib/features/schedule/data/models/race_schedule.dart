class SessionTime {
  final String date;
  final String time;

  const SessionTime({
    required this.date,
    required this.time,
  });

  factory SessionTime.fromJolpicaJson(Map<String, dynamic> json) {
    return SessionTime(
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
    );
  }

  DateTime? get dateTime {
    try {
      final cleaned = time.endsWith('Z') ? time : '${time}Z';
      return DateTime.parse('${date}T$cleaned');
    } catch (_) {
      return null;
    }
  }
}

class RaceSchedule {
  final String season;
  final String round;
  final String raceName;
  final String circuitId;
  final String circuitName;
  final String country;
  final String locality;
  final String date;
  final String time;
  final SessionTime? firstPractice;
  final SessionTime? secondPractice;
  final SessionTime? thirdPractice;
  final SessionTime? qualifying;
  final SessionTime? sprint;
  final double? latitude;
  final double? longitude;

  const RaceSchedule({
    required this.season,
    required this.round,
    required this.raceName,
    required this.circuitId,
    required this.circuitName,
    required this.country,
    required this.locality,
    required this.date,
    required this.time,
    this.firstPractice,
    this.secondPractice,
    this.thirdPractice,
    this.qualifying,
    this.sprint,
    this.latitude,
    this.longitude,
  });

  factory RaceSchedule.fromJolpicaJson(Map<String, dynamic> json) {
    final circuit = json['Circuit'] as Map<String, dynamic>? ?? {};
    final location = circuit['Location'] as Map<String, dynamic>? ?? {};

    return RaceSchedule(
      season: json['season'] as String? ?? '',
      round: json['round'] as String? ?? '',
      raceName: json['raceName'] as String? ?? '',
      circuitId: circuit['circuitId'] as String? ?? '',
      circuitName: circuit['circuitName'] as String? ?? '',
      country: location['country'] as String? ?? '',
      locality: location['locality'] as String? ?? '',
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
      firstPractice: json['FirstPractice'] != null
          ? SessionTime.fromJolpicaJson(json['FirstPractice'] as Map<String, dynamic>)
          : null,
      secondPractice: json['SecondPractice'] != null
          ? SessionTime.fromJolpicaJson(json['SecondPractice'] as Map<String, dynamic>)
          : null,
      thirdPractice: json['ThirdPractice'] != null
          ? SessionTime.fromJolpicaJson(json['ThirdPractice'] as Map<String, dynamic>)
          : null,
      qualifying: json['Qualifying'] != null
          ? SessionTime.fromJolpicaJson(json['Qualifying'] as Map<String, dynamic>)
          : null,
      sprint: json['Sprint'] != null
          ? SessionTime.fromJolpicaJson(json['Sprint'] as Map<String, dynamic>)
          : null,
      latitude: double.tryParse(location['lat']?.toString() ?? ''),
      longitude: double.tryParse(location['long']?.toString() ?? ''),
    );
  }

  /// Parses the full API response and returns a list of races.
  static List<RaceSchedule> fromJolpicaResponse(Map<String, dynamic> json) {
    final mrData = json['MRData'] as Map<String, dynamic>? ?? {};
    final raceTable = mrData['RaceTable'] as Map<String, dynamic>? ?? {};
    final races = raceTable['Races'] as List<dynamic>? ?? [];

    return races
        .map((r) => RaceSchedule.fromJolpicaJson(r as Map<String, dynamic>))
        .toList();
  }

  DateTime? get raceDateTime {
    try {
      final cleaned = time.endsWith('Z') ? time : '${time}Z';
      return DateTime.parse('${date}T$cleaned');
    } catch (_) {
      try {
        return DateTime.parse(date);
      } catch (_) {
        return null;
      }
    }
  }

  bool get isPast {
    final dt = raceDateTime;
    if (dt == null) return false;
    return dt.isBefore(DateTime.now());
  }
}
