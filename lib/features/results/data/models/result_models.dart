class RaceResult {
  final int position;
  final String positionText;
  final String number;
  final double points;
  final String driverId;
  final String givenName;
  final String familyName;
  final String driverCode;
  final String constructorName;
  final String constructorId;
  final int grid;
  final int laps;
  final String status;
  final String? timeText;
  final String? fastestLapTime;
  final String? fastestLapRank;
  final String? fastestLapLap;

  const RaceResult({
    required this.position,
    required this.positionText,
    required this.number,
    required this.points,
    required this.driverId,
    required this.givenName,
    required this.familyName,
    required this.driverCode,
    required this.constructorName,
    required this.constructorId,
    required this.grid,
    required this.laps,
    required this.status,
    this.timeText,
    this.fastestLapTime,
    this.fastestLapRank,
    this.fastestLapLap,
  });

  factory RaceResult.fromJolpicaJson(Map<String, dynamic> json) {
    final driver = json['Driver'] as Map<String, dynamic>;
    final constructor = json['Constructor'] as Map<String, dynamic>;
    final time = json['Time'] as Map<String, dynamic>?;
    final fastestLap = json['FastestLap'] as Map<String, dynamic>?;

    return RaceResult(
      position: int.tryParse(json['position']?.toString() ?? '') ?? 0,
      positionText: json['positionText']?.toString() ?? '',
      number: json['number']?.toString() ?? '',
      points: double.tryParse(json['points']?.toString() ?? '') ?? 0,
      driverId: driver['driverId']?.toString() ?? '',
      givenName: driver['givenName']?.toString() ?? '',
      familyName: driver['familyName']?.toString() ?? '',
      driverCode: driver['code']?.toString() ?? '',
      constructorName: constructor['name']?.toString() ?? '',
      constructorId: constructor['constructorId']?.toString() ?? '',
      grid: int.tryParse(json['grid']?.toString() ?? '') ?? 0,
      laps: int.tryParse(json['laps']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? '',
      timeText: time?['time']?.toString(),
      fastestLapTime: fastestLap?['Time']?['time']?.toString(),
      fastestLapRank: fastestLap?['rank']?.toString(),
      fastestLapLap: fastestLap?['lap']?.toString(),
    );
  }

  /// The change from grid position to finish position.
  /// Positive means gained positions, negative means lost.
  int get gridDelta => grid - position;

  Map<String, dynamic> toJson() => {
        'position': position,
        'positionText': positionText,
        'number': number,
        'points': points,
        'driverId': driverId,
        'givenName': givenName,
        'familyName': familyName,
        'driverCode': driverCode,
        'constructorName': constructorName,
        'constructorId': constructorId,
        'grid': grid,
        'laps': laps,
        'status': status,
        'timeText': timeText,
        'fastestLapTime': fastestLapTime,
        'fastestLapRank': fastestLapRank,
        'fastestLapLap': fastestLapLap,
      };

  factory RaceResult.fromJson(Map<String, dynamic> json) {
    return RaceResult(
      position: json['position'] as int,
      positionText: json['positionText'] as String,
      number: json['number'] as String,
      points: (json['points'] as num).toDouble(),
      driverId: json['driverId'] as String,
      givenName: json['givenName'] as String,
      familyName: json['familyName'] as String,
      driverCode: json['driverCode'] as String,
      constructorName: json['constructorName'] as String,
      constructorId: json['constructorId'] as String,
      grid: json['grid'] as int,
      laps: json['laps'] as int,
      status: json['status'] as String,
      timeText: json['timeText'] as String?,
      fastestLapTime: json['fastestLapTime'] as String?,
      fastestLapRank: json['fastestLapRank'] as String?,
      fastestLapLap: json['fastestLapLap'] as String?,
    );
  }
}

class QualifyingResult {
  final int position;
  final String number;
  final String driverId;
  final String givenName;
  final String familyName;
  final String driverCode;
  final String constructorName;
  final String constructorId;
  final String? q1;
  final String? q2;
  final String? q3;

  const QualifyingResult({
    required this.position,
    required this.number,
    required this.driverId,
    required this.givenName,
    required this.familyName,
    required this.driverCode,
    required this.constructorName,
    required this.constructorId,
    this.q1,
    this.q2,
    this.q3,
  });

  factory QualifyingResult.fromJolpicaJson(Map<String, dynamic> json) {
    final driver = json['Driver'] as Map<String, dynamic>;
    final constructor = json['Constructor'] as Map<String, dynamic>;

    return QualifyingResult(
      position: int.tryParse(json['position']?.toString() ?? '') ?? 0,
      number: json['number']?.toString() ?? '',
      driverId: driver['driverId']?.toString() ?? '',
      givenName: driver['givenName']?.toString() ?? '',
      familyName: driver['familyName']?.toString() ?? '',
      driverCode: driver['code']?.toString() ?? '',
      constructorName: constructor['name']?.toString() ?? '',
      constructorId: constructor['constructorId']?.toString() ?? '',
      q1: json['Q1']?.toString(),
      q2: json['Q2']?.toString(),
      q3: json['Q3']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'position': position,
        'number': number,
        'driverId': driverId,
        'givenName': givenName,
        'familyName': familyName,
        'driverCode': driverCode,
        'constructorName': constructorName,
        'constructorId': constructorId,
        'q1': q1,
        'q2': q2,
        'q3': q3,
      };

  factory QualifyingResult.fromJson(Map<String, dynamic> json) {
    return QualifyingResult(
      position: json['position'] as int,
      number: json['number'] as String,
      driverId: json['driverId'] as String,
      givenName: json['givenName'] as String,
      familyName: json['familyName'] as String,
      driverCode: json['driverCode'] as String,
      constructorName: json['constructorName'] as String,
      constructorId: json['constructorId'] as String,
      q1: json['q1'] as String?,
      q2: json['q2'] as String?,
      q3: json['q3'] as String?,
    );
  }
}
