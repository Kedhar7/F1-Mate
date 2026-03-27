class DriverInfo {
  final String driverId;
  final String permanentNumber;
  final String code;
  final String givenName;
  final String familyName;
  final String dateOfBirth;
  final String nationality;
  final String url;
  final String? headshotUrl;
  final String? teamName;
  final String? teamColor;
  final String? driverNumber;

  const DriverInfo({
    required this.driverId,
    required this.permanentNumber,
    required this.code,
    required this.givenName,
    required this.familyName,
    required this.dateOfBirth,
    required this.nationality,
    required this.url,
    this.headshotUrl,
    this.teamName,
    this.teamColor,
    this.driverNumber,
  });

  String get fullName => '$givenName $familyName';

  factory DriverInfo.fromJolpicaJson(Map<String, dynamic> json) {
    return DriverInfo(
      driverId: json['driverId']?.toString() ?? '',
      permanentNumber: json['permanentNumber']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      givenName: json['givenName']?.toString() ?? '',
      familyName: json['familyName']?.toString() ?? '',
      dateOfBirth: json['dateOfBirth']?.toString() ?? '',
      nationality: json['nationality']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
    );
  }

  /// Returns a new DriverInfo enriched with OpenF1 data (headshot, team info).
  DriverInfo enrichWithOpenF1(Map<String, dynamic> data) {
    return DriverInfo(
      driverId: driverId,
      permanentNumber: permanentNumber,
      code: code,
      givenName: givenName,
      familyName: familyName,
      dateOfBirth: dateOfBirth,
      nationality: nationality,
      url: url,
      headshotUrl: data['headshot_url']?.toString(),
      teamName: data['team_name']?.toString(),
      teamColor: data['team_colour']?.toString(),
      driverNumber: data['driver_number']?.toString() ?? permanentNumber,
    );
  }

  Map<String, dynamic> toJson() => {
        'driverId': driverId,
        'permanentNumber': permanentNumber,
        'code': code,
        'givenName': givenName,
        'familyName': familyName,
        'dateOfBirth': dateOfBirth,
        'nationality': nationality,
        'url': url,
        'headshotUrl': headshotUrl,
        'teamName': teamName,
        'teamColor': teamColor,
        'driverNumber': driverNumber,
      };

  factory DriverInfo.fromJson(Map<String, dynamic> json) {
    return DriverInfo(
      driverId: json['driverId'] as String,
      permanentNumber: json['permanentNumber'] as String,
      code: json['code'] as String,
      givenName: json['givenName'] as String,
      familyName: json['familyName'] as String,
      dateOfBirth: json['dateOfBirth'] as String,
      nationality: json['nationality'] as String,
      url: json['url'] as String,
      headshotUrl: json['headshotUrl'] as String?,
      teamName: json['teamName'] as String?,
      teamColor: json['teamColor'] as String?,
      driverNumber: json['driverNumber'] as String?,
    );
  }
}
