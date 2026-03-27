import 'package:flutter/material.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/features/live_timing/data/models/live_models.dart';
import 'package:f1_mate/features/live_timing/presentation/widgets/driver_timing_row.dart';
import 'package:f1_mate/features/live_timing/providers/live_timing_provider.dart';

class TimingTower extends StatelessWidget {
  const TimingTower({
    super.key,
    required this.state,
    required this.drivers,
  });

  final LiveTimingState state;
  final List<OpenF1Driver> drivers;

  @override
  Widget build(BuildContext context) {
    // Build ordered driver list by position.
    final driverMap = <int, OpenF1Driver>{};
    for (final d in drivers) {
      driverMap[d.driverNumber] = d;
    }

    // Sort positions.
    final sortedPositions = state.positions.values.toList()
      ..sort((a, b) => a.position.compareTo(b.position));

    if (sortedPositions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Waiting for position data...',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    // Count pit stops per driver from stints.
    final pitStopsMap = <int, int>{};
    for (final stint in state.stints) {
      pitStopsMap[stint.driverNumber] =
          (pitStopsMap[stint.driverNumber] ?? 0);
    }
    for (final entry in pitStopsMap.entries) {
      // Number of stints - 1 = pit stops.
      final stintCount = state.stints
          .where((s) => s.driverNumber == entry.key)
          .length;
      pitStopsMap[entry.key] = (stintCount - 1).clamp(0, 99);
    }

    // Find current stint per driver (highest stint number).
    final currentStintMap = <int, LiveStint>{};
    for (final stint in state.stints) {
      final existing = currentStintMap[stint.driverNumber];
      if (existing == null || stint.stintNumber > existing.stintNumber) {
        currentStintMap[stint.driverNumber] = stint;
      }
    }

    return Column(
      children: [
        // Header row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(
              bottom: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 36),
              const SizedBox(width: 11), // color bar + gap
              SizedBox(
                width: 40,
                child: Text('DRV',
                    style: AppTextStyles.label.copyWith(fontSize: 9)),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text('INT',
                    style: AppTextStyles.label.copyWith(fontSize: 9),
                    textAlign: TextAlign.right),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: Text('GAP',
                    style: AppTextStyles.label.copyWith(fontSize: 9),
                    textAlign: TextAlign.right),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: Text('LAST',
                    style: AppTextStyles.label.copyWith(fontSize: 9),
                    textAlign: TextAlign.right),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 24,
                child: Text('T',
                    style: AppTextStyles.label.copyWith(fontSize: 9),
                    textAlign: TextAlign.center),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 20,
                child: Text('PIT',
                    style: AppTextStyles.label.copyWith(fontSize: 9),
                    textAlign: TextAlign.center),
              ),
            ],
          ),
        ),

        // Driver rows with implicit animation via AnimatedSwitcher on keys.
        ...sortedPositions.map((pos) {
          final driver = driverMap[pos.driverNumber];
          if (driver == null) return const SizedBox.shrink();

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: DriverTimingRow(
              key: ValueKey('${pos.driverNumber}_${pos.position}'),
              position: pos.position,
              driver: driver,
              interval: state.intervals[pos.driverNumber],
              lastLap: state.latestLaps[pos.driverNumber],
              currentStint: currentStintMap[pos.driverNumber],
              pitStops: pitStopsMap[pos.driverNumber] ?? 0,
            ),
          );
        }),
      ],
    );
  }
}
