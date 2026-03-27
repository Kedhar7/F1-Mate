import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/features/schedule/data/models/race_schedule.dart';
import 'package:f1_mate/features/schedule/data/repositories/schedule_repository.dart';
import 'package:f1_mate/features/live_timing/providers/live_timing_provider.dart';

/// Watches the schedule and returns the next upcoming race.
final homeNextRaceProvider = FutureProvider<RaceSchedule?>((ref) async {
  return ref.watch(nextRaceProvider.future);
});

/// Checks whether a live session is currently active via OpenF1.
final homeLiveSessionProvider = Provider<bool>((ref) {
  final sessionAsync = ref.watch(liveSessionProvider);
  return sessionAsync.whenOrNull(
        data: (session) => session?.isLikelyActive ?? false,
      ) ??
      false;
});
