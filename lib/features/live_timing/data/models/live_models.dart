class LivePosition {
  final String date;
  final int driverNumber;
  final int meetingKey;
  final int position;
  final int sessionKey;

  const LivePosition({
    required this.date,
    required this.driverNumber,
    required this.meetingKey,
    required this.position,
    required this.sessionKey,
  });

  factory LivePosition.fromJson(Map<String, dynamic> json) {
    return LivePosition(
      date: json['date'] as String,
      driverNumber: json['driver_number'] as int,
      meetingKey: json['meeting_key'] as int,
      position: json['position'] as int,
      sessionKey: json['session_key'] as int,
    );
  }
}

class LiveInterval {
  final String date;
  final int driverNumber;
  final dynamic gapToLeader;
  final dynamic interval;
  final int meetingKey;
  final int sessionKey;

  const LiveInterval({
    required this.date,
    required this.driverNumber,
    required this.gapToLeader,
    required this.interval,
    required this.meetingKey,
    required this.sessionKey,
  });

  factory LiveInterval.fromJson(Map<String, dynamic> json) {
    return LiveInterval(
      date: json['date'] as String,
      driverNumber: json['driver_number'] as int,
      gapToLeader: json['gap_to_leader'],
      interval: json['interval'],
      meetingKey: json['meeting_key'] as int,
      sessionKey: json['session_key'] as int,
    );
  }
}

class LiveLap {
  final String dateStart;
  final int driverNumber;
  final double? durationSector1;
  final double? durationSector2;
  final double? durationSector3;
  final double? i1Speed;
  final double? i2Speed;
  final bool? isPitOutLap;
  final double? lapDuration;
  final int lapNumber;
  final int meetingKey;
  final int sessionKey;

  const LiveLap({
    required this.dateStart,
    required this.driverNumber,
    required this.durationSector1,
    required this.durationSector2,
    required this.durationSector3,
    required this.i1Speed,
    required this.i2Speed,
    required this.isPitOutLap,
    required this.lapDuration,
    required this.lapNumber,
    required this.meetingKey,
    required this.sessionKey,
  });

  factory LiveLap.fromJson(Map<String, dynamic> json) {
    return LiveLap(
      dateStart: json['date_start'] as String,
      driverNumber: json['driver_number'] as int,
      durationSector1: (json['duration_sector_1'] as num?)?.toDouble(),
      durationSector2: (json['duration_sector_2'] as num?)?.toDouble(),
      durationSector3: (json['duration_sector_3'] as num?)?.toDouble(),
      i1Speed: (json['i1_speed'] as num?)?.toDouble(),
      i2Speed: (json['i2_speed'] as num?)?.toDouble(),
      isPitOutLap: json['is_pit_out_lap'] as bool?,
      lapDuration: (json['lap_duration'] as num?)?.toDouble(),
      lapNumber: json['lap_number'] as int,
      meetingKey: json['meeting_key'] as int,
      sessionKey: json['session_key'] as int,
    );
  }
}

class LiveStint {
  final String compound;
  final int driverNumber;
  final int? lapEnd;
  final int lapStart;
  final int meetingKey;
  final int sessionKey;
  final int stintNumber;
  final int tyreAgeAtStart;

  const LiveStint({
    required this.compound,
    required this.driverNumber,
    required this.lapEnd,
    required this.lapStart,
    required this.meetingKey,
    required this.sessionKey,
    required this.stintNumber,
    required this.tyreAgeAtStart,
  });

  factory LiveStint.fromJson(Map<String, dynamic> json) {
    return LiveStint(
      compound: json['compound'] as String? ?? 'UNKNOWN',
      driverNumber: json['driver_number'] as int,
      lapEnd: json['lap_end'] as int?,
      lapStart: json['lap_start'] as int? ?? 1,
      meetingKey: json['meeting_key'] as int,
      sessionKey: json['session_key'] as int,
      stintNumber: json['stint_number'] as int? ?? 1,
      tyreAgeAtStart: json['tyre_age_at_start'] as int? ?? 0,
    );
  }
}

class RaceControlMessage {
  final String date;
  final String category;
  final String? flag;
  final String message;
  final String? scope;
  final int? driverNumber;
  final int meetingKey;
  final int sessionKey;

  const RaceControlMessage({
    required this.date,
    required this.category,
    required this.flag,
    required this.message,
    required this.scope,
    required this.driverNumber,
    required this.meetingKey,
    required this.sessionKey,
  });

  factory RaceControlMessage.fromJson(Map<String, dynamic> json) {
    return RaceControlMessage(
      date: json['date'] as String,
      category: json['category'] as String? ?? '',
      flag: json['flag'] as String?,
      message: json['message'] as String? ?? '',
      scope: json['scope'] as String?,
      driverNumber: json['driver_number'] as int?,
      meetingKey: json['meeting_key'] as int,
      sessionKey: json['session_key'] as int,
    );
  }
}

class WeatherData {
  final String date;
  final double? airTemperature;
  final double? humidity;
  final double? pressure;
  final int? rainfall;
  final double? trackTemperature;
  final int? windDirection;
  final double? windSpeed;
  final int meetingKey;
  final int sessionKey;

  const WeatherData({
    required this.date,
    required this.airTemperature,
    required this.humidity,
    required this.pressure,
    required this.rainfall,
    required this.trackTemperature,
    required this.windDirection,
    required this.windSpeed,
    required this.meetingKey,
    required this.sessionKey,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      date: json['date'] as String,
      airTemperature: (json['air_temperature'] as num?)?.toDouble(),
      humidity: (json['humidity'] as num?)?.toDouble(),
      pressure: (json['pressure'] as num?)?.toDouble(),
      rainfall: json['rainfall'] as int?,
      trackTemperature: (json['track_temperature'] as num?)?.toDouble(),
      windDirection: json['wind_direction'] as int?,
      windSpeed: (json['wind_speed'] as num?)?.toDouble(),
      meetingKey: json['meeting_key'] as int,
      sessionKey: json['session_key'] as int,
    );
  }
}

class LiveSession {
  final int sessionKey;
  final String sessionName;
  final String sessionType;
  final int meetingKey;
  final String dateStart;
  final String? dateEnd;
  final String circuitShortName;
  final String countryName;
  final int year;

  const LiveSession({
    required this.sessionKey,
    required this.sessionName,
    required this.sessionType,
    required this.meetingKey,
    required this.dateStart,
    required this.dateEnd,
    required this.circuitShortName,
    required this.countryName,
    required this.year,
  });

  factory LiveSession.fromJson(Map<String, dynamic> json) {
    return LiveSession(
      sessionKey: json['session_key'] as int,
      sessionName: json['session_name'] as String? ?? '',
      sessionType: json['session_type'] as String? ?? '',
      meetingKey: json['meeting_key'] as int,
      dateStart: json['date_start'] as String? ?? '',
      dateEnd: json['date_end'] as String?,
      circuitShortName: json['circuit_short_name'] as String? ?? '',
      countryName: json['country_name'] as String? ?? '',
      year: json['year'] as int? ?? 0,
    );
  }

  bool get isLikelyActive {
    final start = DateTime.tryParse(dateStart);
    if (start == null) return false;
    final now = DateTime.now().toUtc();
    final end = dateEnd != null ? DateTime.tryParse(dateEnd!) : null;
    if (end != null) {
      return now.isAfter(start) && now.isBefore(end.add(const Duration(hours: 1)));
    }
    // No end date: consider active if started within last 4 hours.
    return now.isAfter(start) &&
        now.isBefore(start.add(const Duration(hours: 4)));
  }
}

// Note: Color helper is an extension since this is a pure Dart model file.
// Use openF1DriverTeamColor(driver) from presentation layer or the extension below.

class OpenF1Driver {
  final int driverNumber;
  final String broadcastName;
  final String fullName;
  final String nameAcronym;
  final String teamName;
  final String teamColour;
  final String? headshotUrl;
  final String? countryCode;
  final int sessionKey;

  const OpenF1Driver({
    required this.driverNumber,
    required this.broadcastName,
    required this.fullName,
    required this.nameAcronym,
    required this.teamName,
    required this.teamColour,
    required this.headshotUrl,
    required this.countryCode,
    required this.sessionKey,
  });

  factory OpenF1Driver.fromJson(Map<String, dynamic> json) {
    return OpenF1Driver(
      driverNumber: json['driver_number'] as int,
      broadcastName: json['broadcast_name'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      nameAcronym: json['name_acronym'] as String? ?? '',
      teamName: json['team_name'] as String? ?? '',
      teamColour: json['team_colour'] as String? ?? 'FFFFFF',
      headshotUrl: json['headshot_url'] as String?,
      countryCode: json['country_code'] as String?,
      sessionKey: json['session_key'] as int,
    );
  }

}
