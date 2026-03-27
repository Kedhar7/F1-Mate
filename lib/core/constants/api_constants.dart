class ApiConstants {
  ApiConstants._();

  // Jolpica (Ergast-compatible) API
  static const String jolpicaBaseUrl = 'https://api.jolpi.ca/ergast/f1';

  // Jolpica endpoints
  static String currentSeasonSchedule(int year) => '/$year.json';
  static String raceResults(int year, int round) => '/$year/$round/results.json';
  static String qualifyingResults(int year, int round) => '/$year/$round/qualifying.json';
  static String sprintResults(int year, int round) => '/$year/$round/sprint.json';
  static String driverStandings(int year) => '/$year/driverStandings.json';
  static String constructorStandings(int year) => '/$year/constructorStandings.json';
  static String drivers(int year) => '/$year/drivers.json';
  static String constructors(int year) => '/$year/constructors.json';
  static String circuits(int year) => '/$year/circuits.json';
  static String laps(int year, int round) => '/$year/$round/laps.json';
  static String pitStops(int year, int round) => '/$year/$round/pitstops.json';
  static String lastRaceResults() => '/current/last/results.json';

  // OpenF1 API
  static const String openF1BaseUrl = 'https://api.openf1.org/v1';

  // OpenF1 endpoints
  static const String openF1Sessions = '/sessions';
  static const String openF1Drivers = '/drivers';
  static const String openF1Position = '/position';
  static const String openF1CarData = '/car_data';
  static const String openF1Intervals = '/intervals';
  static const String openF1Laps = '/laps';
  static const String openF1Location = '/location';
  static const String openF1Meetings = '/meetings';
  static const String openF1Pit = '/pit';
  static const String openF1Stints = '/stints';
  static const String openF1TeamRadio = '/team_radio';
  static const String openF1Weather = '/weather';
  static const String openF1RaceControl = '/race_control';
}
