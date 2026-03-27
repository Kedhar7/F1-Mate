import 'package:flutter/material.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/core/widgets/position_badge.dart';
import 'package:f1_mate/core/widgets/tire_indicator.dart';
import 'package:f1_mate/features/live_timing/data/models/live_models.dart';

class DriverTimingRow extends StatelessWidget {
  const DriverTimingRow({
    super.key,
    required this.position,
    required this.driver,
    this.interval,
    this.lastLap,
    this.currentStint,
    this.pitStops = 0,
  });

  final int position;
  final OpenF1Driver driver;
  final LiveInterval? interval;
  final LiveLap? lastLap;
  final LiveStint? currentStint;
  final int pitStops;

  Color get _teamColor {
    try {
      return Color(int.parse('FF${driver.teamColour}', radix: 16));
    } catch (_) {
      return AppColors.textSecondary;
    }
  }

  String _formatInterval(dynamic value) {
    if (value == null) return '--';
    if (value is num) {
      if (value == 0) return '--';
      return '+${value.toStringAsFixed(3)}';
    }
    return value.toString();
  }

  String _formatLapTime(double? duration) {
    if (duration == null) return '--';
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    if (minutes > 0) {
      return '$minutes:${seconds.toStringAsFixed(3).padLeft(6, '0')}';
    }
    return seconds.toStringAsFixed(3);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Position
          SizedBox(
            width: 32,
            child: PositionBadge(position: position, size: 26),
          ),
          const SizedBox(width: 4),

          // Team color bar
          Container(
            width: 3,
            height: 32,
            decoration: BoxDecoration(
              color: _teamColor,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          const SizedBox(width: 8),

          // Driver code
          SizedBox(
            width: 40,
            child: Text(
              driver.nameAcronym,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Interval to car ahead
          Expanded(
            flex: 3,
            child: Text(
              position == 1 ? 'INTERVAL' : _formatInterval(interval?.interval),
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: TextAlign.right,
            ),
          ),

          const SizedBox(width: 6),

          // Gap to leader
          Expanded(
            flex: 3,
            child: Text(
              position == 1 ? 'LEADER' : _formatInterval(interval?.gapToLeader),
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: TextAlign.right,
            ),
          ),

          const SizedBox(width: 6),

          // Last lap time
          Expanded(
            flex: 3,
            child: Text(
              _formatLapTime(lastLap?.lapDuration),
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: TextAlign.right,
            ),
          ),

          const SizedBox(width: 8),

          // Tire compound
          SizedBox(
            width: 24,
            child: currentStint != null
                ? TireIndicator(compound: currentStint!.compound)
                : const SizedBox.shrink(),
          ),

          const SizedBox(width: 6),

          // Pit stops
          SizedBox(
            width: 20,
            child: Text(
              pitStops > 0 ? '$pitStops' : '',
              style: AppTextStyles.label.copyWith(fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
