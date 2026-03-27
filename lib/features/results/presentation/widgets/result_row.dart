import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/widgets/position_badge.dart';
import 'package:f1_mate/features/results/data/models/result_models.dart';

class RaceResultRow extends StatelessWidget {
  const RaceResultRow({super.key, required this.result});

  final RaceResult result;

  @override
  Widget build(BuildContext context) {
    final teamColor = AppColors.teamColor(result.constructorId);
    final isFastestLap = result.fastestLapRank == '1';
    final isRetired = result.status != 'Finished' &&
        !result.status.startsWith('+');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Team color bar
              Container(width: 4, color: teamColor),
              const SizedBox(width: 12),

              // Position badge
              PositionBadge(position: result.position),
              const SizedBox(width: 12),

              // Driver info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            result.familyName,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            result.driverCode,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        result.constructorName,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Time / status + grid delta
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Time or status
                    if (isRetired)
                      Text(
                        result.status,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.error,
                        ),
                      )
                    else
                      Text(
                        result.timeText ?? '',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Fastest lap badge
                        if (isFastestLap) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.fastestLap,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'FL',
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        // Grid delta
                        _GridDelta(delta: result.gridDelta, grid: result.grid),
                        // Points
                        if (result.points > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.f1Red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '+${result.points.toStringAsFixed(result.points % 1 == 0 ? 0 : 0)}',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.f1Red,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridDelta extends StatelessWidget {
  const _GridDelta({required this.delta, required this.grid});

  final int delta;
  final int grid;

  @override
  Widget build(BuildContext context) {
    if (grid == 0) {
      // Pit lane start
      return Text(
        'PIT',
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      );
    }

    final Color color;
    final IconData icon;

    if (delta > 0) {
      color = AppColors.success;
      icon = Icons.arrow_upward_rounded;
    } else if (delta < 0) {
      color = AppColors.error;
      icon = Icons.arrow_downward_rounded;
    } else {
      return Text(
        'P$grid',
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        Text(
          '${delta.abs()}',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class QualifyingResultRow extends StatelessWidget {
  const QualifyingResultRow({super.key, required this.result});

  final QualifyingResult result;

  @override
  Widget build(BuildContext context) {
    final teamColor = AppColors.teamColor(result.constructorId);

    // Determine best qualifying time
    final bestTime = result.q3 ?? result.q2 ?? result.q1;
    final eliminatedIn = result.q3 != null
        ? null
        : result.q2 != null
            ? 'Q2'
            : result.q1 != null
                ? 'Q1'
                : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Team color bar
              Container(width: 4, color: teamColor),
              const SizedBox(width: 12),

              // Position
              PositionBadge(position: result.position),
              const SizedBox(width: 12),

              // Driver info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            result.familyName,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            result.driverCode,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        result.constructorName,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Qualifying times
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Best time
                    Text(
                      bestTime ?? '--',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Session times
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _QSessionTime(label: 'Q1', time: result.q1),
                        const SizedBox(width: 8),
                        _QSessionTime(label: 'Q2', time: result.q2),
                        const SizedBox(width: 8),
                        _QSessionTime(label: 'Q3', time: result.q3),
                      ],
                    ),
                    if (eliminatedIn != null && result.q3 == null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Out in $eliminatedIn',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: AppColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QSessionTime extends StatelessWidget {
  const _QSessionTime({required this.label, required this.time});

  final String label;
  final String? time;

  @override
  Widget build(BuildContext context) {
    final hasTime = time != null;

    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: hasTime ? AppColors.textSecondary : AppColors.divider,
          ),
        ),
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hasTime ? AppColors.success : AppColors.divider,
          ),
        ),
      ],
    );
  }
}
