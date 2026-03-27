import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/features/live_timing/data/models/live_models.dart';
import 'package:f1_mate/features/live_timing/data/repositories/live_timing_repository.dart';

// ---------------------------------------------------------------------------
// Session provider
// ---------------------------------------------------------------------------

final liveSessionProvider = FutureProvider<LiveSession?>((ref) async {
  final repo = ref.watch(liveTimingRepositoryProvider);
  try {
    return await repo.getLatestSession();
  } catch (_) {
    return null;
  }
});

// ---------------------------------------------------------------------------
// Drivers provider (keyed by session)
// ---------------------------------------------------------------------------

final liveDriversProvider =
    FutureProvider.family<List<OpenF1Driver>, int>((ref, sessionKey) async {
  final repo = ref.watch(liveTimingRepositoryProvider);
  return repo.getDrivers(sessionKey);
});

// ---------------------------------------------------------------------------
// Combined live-timing state
// ---------------------------------------------------------------------------

class LiveTimingState {
  final Map<int, LivePosition> positions; // driverNumber -> latest position
  final Map<int, LiveInterval> intervals; // driverNumber -> latest interval
  final Map<int, LiveLap> latestLaps; // driverNumber -> latest lap
  final List<LiveStint> stints;
  final List<RaceControlMessage> raceControl;
  final WeatherData? weather;
  final bool isLoading;
  final String? error;

  const LiveTimingState({
    this.positions = const {},
    this.intervals = const {},
    this.latestLaps = const {},
    this.stints = const [],
    this.raceControl = const [],
    this.weather,
    this.isLoading = false,
    this.error,
  });

  LiveTimingState copyWith({
    Map<int, LivePosition>? positions,
    Map<int, LiveInterval>? intervals,
    Map<int, LiveLap>? latestLaps,
    List<LiveStint>? stints,
    List<RaceControlMessage>? raceControl,
    WeatherData? weather,
    bool? isLoading,
    String? error,
  }) {
    return LiveTimingState(
      positions: positions ?? this.positions,
      intervals: intervals ?? this.intervals,
      latestLaps: latestLaps ?? this.latestLaps,
      stints: stints ?? this.stints,
      raceControl: raceControl ?? this.raceControl,
      weather: weather ?? this.weather,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ---------------------------------------------------------------------------
// Notifier with periodic polling
// ---------------------------------------------------------------------------

class LiveTimingNotifier extends StateNotifier<LiveTimingState> {
  LiveTimingNotifier(this._repo, this._sessionKey)
      : super(const LiveTimingState(isLoading: true)) {
    _init();
  }

  final LiveTimingRepository _repo;
  final int _sessionKey;

  Timer? _fastTimer; // positions + intervals (5 s)
  Timer? _medTimer; // stints + race control (10 s)
  Timer? _slowTimer; // weather (30 s)

  String? _lastPositionDate;
  String? _lastWeatherDate;

  Future<void> _init() async {
    await _fetchAll();

    _fastTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _fetchFast(),
    );
    _medTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _fetchMedium(),
    );
    _slowTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _fetchSlow(),
    );
  }

  Future<void> _fetchAll() async {
    try {
      await Future.wait([
        _fetchFast(),
        _fetchMedium(),
        _fetchSlow(),
      ]);
      if (state.isLoading) {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _fetchFast() async {
    try {
      final positionsRaw = await _repo.getPositions(
        _sessionKey,
        lastDate: _lastPositionDate,
      );

      // Merge: keep latest position per driver
      final merged = Map<int, LivePosition>.from(state.positions);
      for (final p in positionsRaw) {
        merged[p.driverNumber] = p;
      }
      if (positionsRaw.isNotEmpty) {
        _lastPositionDate = positionsRaw.last.date;
      }

      final intervalsRaw = await _repo.getIntervals(_sessionKey);
      final intervalsMap = <int, LiveInterval>{};
      for (final i in intervalsRaw) {
        intervalsMap[i.driverNumber] = i;
      }

      state = state.copyWith(
        positions: merged,
        intervals: intervalsMap,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      debugPrint('LiveTiming fast poll error: $e');
    }
  }

  Future<void> _fetchMedium() async {
    try {
      final stints = await _repo.getStints(_sessionKey);
      final rc = await _repo.getRaceControl(_sessionKey);

      // Build latest lap map from stints' context — fetch laps
      final lapsRaw = await _repo.getLaps(_sessionKey);
      final latestLaps = <int, LiveLap>{};
      for (final lap in lapsRaw) {
        final existing = latestLaps[lap.driverNumber];
        if (existing == null || lap.lapNumber > existing.lapNumber) {
          latestLaps[lap.driverNumber] = lap;
        }
      }

      state = state.copyWith(
        stints: stints,
        raceControl: rc,
        latestLaps: latestLaps,
      );
    } catch (e) {
      debugPrint('LiveTiming medium poll error: $e');
    }
  }

  Future<void> _fetchSlow() async {
    try {
      final weatherList = await _repo.getWeather(
        _sessionKey,
        lastDate: _lastWeatherDate,
      );
      if (weatherList.isNotEmpty) {
        _lastWeatherDate = weatherList.last.date;
        state = state.copyWith(weather: weatherList.last);
      }
    } catch (e) {
      debugPrint('LiveTiming slow poll error: $e');
    }
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    _lastPositionDate = null;
    _lastWeatherDate = null;
    await _fetchAll();
  }

  @override
  void dispose() {
    _fastTimer?.cancel();
    _medTimer?.cancel();
    _slowTimer?.cancel();
    super.dispose();
  }
}

final liveTimingNotifierProvider = StateNotifierProvider.autoDispose
    .family<LiveTimingNotifier, LiveTimingState, int>((ref, sessionKey) {
  final repo = ref.watch(liveTimingRepositoryProvider);
  return LiveTimingNotifier(repo, sessionKey);
});
