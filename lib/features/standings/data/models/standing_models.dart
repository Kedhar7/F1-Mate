class DriverStanding {
  final String position;
  final String positionText;
  final String points;
  final String wins;
  final String driverId;
  final String givenName;
  final String familyName;
  final String driverCode;
  final String nationality;
  final String constructorName;
  final String constructorId;

  const DriverStanding({
    required this.position,
    required this.positionText,
    required this.points,
    required this.wins,
    required this.driverId,
    required this.givenName,
    required this.familyName,
    required this.driverCode,
    required this.nationality,
    required this.constructorName,
    required this.constructorId,
  });

  String get fullName => '$givenName $familyName';

  factory DriverStanding.fromJolpicaJson(Map<String, dynamic> json) {
    final driver = json['Driver'] as Map<String, dynamic>? ?? {};
    final constructors = json['Constructors'] as List<dynamic>? ?? [];
    final constructor = constructors.isNotEmpty
        ? constructors.first as Map<String, dynamic>
        : <String, dynamic>{};

    return DriverStanding(
      position: json['position'] as String? ?? '',
      positionText: json['positionText'] as String? ?? '',
      points: json['points'] as String? ?? '0',
      wins: json['wins'] as String? ?? '0',
      driverId: driver['driverId'] as String? ?? '',
      givenName: driver['givenName'] as String? ?? '',
      familyName: driver['familyName'] as String? ?? '',
      driverCode: driver['code'] as String? ?? '',
      nationality: driver['nationality'] as String? ?? '',
      constructorName: constructor['name'] as String? ?? '',
      constructorId: constructor['constructorId'] as String? ?? '',
    );
  }

  /// Parses the full API response and returns a list of driver standings.
  static List<DriverStanding> fromJolpicaResponse(Map<String, dynamic> json) {
    final mrData = json['MRData'] as Map<String, dynamic>? ?? {};
    final standingsTable = mrData['StandingsTable'] as Map<String, dynamic>? ?? {};
    final standingsLists = standingsTable['StandingsLists'] as List<dynamic>? ?? [];

    if (standingsLists.isEmpty) return [];

    final firstList = standingsLists.first as Map<String, dynamic>;
    final driverStandings = firstList['DriverStandings'] as List<dynamic>? ?? [];

    return driverStandings
        .map((s) => DriverStanding.fromJolpicaJson(s as Map<String, dynamic>))
        .toList();
  }
}

class ConstructorStanding {
  final String position;
  final String positionText;
  final String points;
  final String wins;
  final String constructorId;
  final String name;
  final String nationality;

  const ConstructorStanding({
    required this.position,
    required this.positionText,
    required this.points,
    required this.wins,
    required this.constructorId,
    required this.name,
    required this.nationality,
  });

  factory ConstructorStanding.fromJolpicaJson(Map<String, dynamic> json) {
    final constructor = json['Constructor'] as Map<String, dynamic>? ?? {};

    return ConstructorStanding(
      position: json['position'] as String? ?? '',
      positionText: json['positionText'] as String? ?? '',
      points: json['points'] as String? ?? '0',
      wins: json['wins'] as String? ?? '0',
      constructorId: constructor['constructorId'] as String? ?? '',
      name: constructor['name'] as String? ?? '',
      nationality: constructor['nationality'] as String? ?? '',
    );
  }

  /// Parses the full API response and returns a list of constructor standings.
  static List<ConstructorStanding> fromJolpicaResponse(Map<String, dynamic> json) {
    final mrData = json['MRData'] as Map<String, dynamic>? ?? {};
    final standingsTable = mrData['StandingsTable'] as Map<String, dynamic>? ?? {};
    final standingsLists = standingsTable['StandingsLists'] as List<dynamic>? ?? [];

    if (standingsLists.isEmpty) return [];

    final firstList = standingsLists.first as Map<String, dynamic>;
    final constructorStandings =
        firstList['ConstructorStandings'] as List<dynamic>? ?? [];

    return constructorStandings
        .map((s) => ConstructorStanding.fromJolpicaJson(s as Map<String, dynamic>))
        .toList();
  }
}
