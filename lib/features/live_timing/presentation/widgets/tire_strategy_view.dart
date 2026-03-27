import 'package:flutter/material.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/features/live_timing/data/models/live_models.dart';

class TireStrategyView extends StatelessWidget {
  const TireStrategyView({
    super.key,
    required this.stints,
    required this.drivers,
    required this.positions,
  });

  final List<LiveStint> stints;
  final List<OpenF1Driver> drivers;
  final Map<int, LivePosition> positions;

  Color _compoundColor(String compound) {
    switch (compound.toUpperCase()) {
      case 'SOFT':
        return AppColors.tireSoft;
      case 'MEDIUM':
        return AppColors.tireMedium;
      case 'HARD':
        return AppColors.tireHard;
      case 'INTERMEDIATE':
        return AppColors.tireIntermediate;
      case 'WET':
        return AppColors.tireWet;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _compoundTextColor(String compound) {
    if (compound.toUpperCase() == 'HARD' ||
        compound.toUpperCase() == 'MEDIUM') {
      return AppColors.textPrimary;
    }
    return AppColors.white;
  }

  String _compoundAbbr(String compound) {
    switch (compound.toUpperCase()) {
      case 'SOFT':
        return 'S';
      case 'MEDIUM':
        return 'M';
      case 'HARD':
        return 'H';
      case 'INTERMEDIATE':
        return 'I';
      case 'WET':
        return 'W';
      default:
        return '?';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Group stints by driver, ordered by position.
    final driverMap = <int, OpenF1Driver>{};
    for (final d in drivers) {
      driverMap[d.driverNumber] = d;
    }

    final stintsByDriver = <int, List<LiveStint>>{};
    for (final s in stints) {
      stintsByDriver.putIfAbsent(s.driverNumber, () => []).add(s);
    }
    for (final list in stintsByDriver.values) {
      list.sort((a, b) => a.stintNumber.compareTo(b.stintNumber));
    }

    // Order drivers by position.
    final orderedDriverNumbers = stintsByDriver.keys.toList()
      ..sort((a, b) {
        final posA = positions[a]?.position ?? 99;
        final posB = positions[b]?.position ?? 99;
        return posA.compareTo(posB);
      });

    // Find max lap for scaling bars.
    int maxLap = 1;
    for (final list in stintsByDriver.values) {
      for (final s in list) {
        final end = s.lapEnd ?? s.lapStart + 5;
        if (end > maxLap) maxLap = end;
      }
    }

    if (orderedDriverNumbers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No stint data available yet.',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: orderedDriverNumbers.length,
      itemBuilder: (context, index) {
        final driverNum = orderedDriverNumbers[index];
        final driver = driverMap[driverNum];
        final driverStints = stintsByDriver[driverNum]!;
        final pos = positions[driverNum]?.position;

        Color teamColor;
        try {
          teamColor =
              Color(int.parse('FF${driver?.teamColour ?? 'FFFFFF'}', radix: 16));
        } catch (_) {
          teamColor = AppColors.textSecondary;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              // Position + driver code
              SizedBox(
                width: 20,
                child: Text(
                  pos != null ? '$pos' : '--',
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: teamColor,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 36,
                child: Text(
                  driver?.nameAcronym ?? '???',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Stacked stint bars
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final totalWidth = constraints.maxWidth;
                    return SizedBox(
                      height: 20,
                      child: Row(
                        children: driverStints.map((stint) {
                          final start = stint.lapStart;
                          final end = stint.lapEnd ?? maxLap;
                          final lapCount = (end - start + 1).clamp(1, maxLap);
                          final width =
                              (lapCount / maxLap * totalWidth).clamp(4.0, totalWidth);

                          final isHard = stint.compound.toUpperCase() == 'HARD';

                          return Container(
                            width: width,
                            margin: const EdgeInsets.only(right: 1),
                            decoration: BoxDecoration(
                              color: _compoundColor(stint.compound),
                              borderRadius: BorderRadius.circular(3),
                              border: isHard
                                  ? Border.all(
                                      color: AppColors.textSecondary,
                                      width: 0.5)
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: width > 16
                                ? Text(
                                    _compoundAbbr(stint.compound),
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color:
                                          _compoundTextColor(stint.compound),
                                    ),
                                  )
                                : null,
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
