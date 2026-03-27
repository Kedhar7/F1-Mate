import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/features/schedule/data/models/race_schedule.dart';

class RaceCard extends StatelessWidget {
  const RaceCard({
    super.key,
    required this.race,
    required this.isNext,
    this.onTap,
  });

  final RaceSchedule race;
  final bool isNext;
  final VoidCallback? onTap;

  String _formatDateRange() {
    final fp1 = race.firstPractice?.dateTime;
    final raceDate = race.raceDateTime;

    if (fp1 != null && raceDate != null) {
      final startFormat = DateFormat('MMM d');
      final endFormat = DateFormat('d');
      return '${startFormat.format(fp1.toLocal())} - ${endFormat.format(raceDate.toLocal())}';
    }

    if (raceDate != null) {
      return DateFormat('MMM d, yyyy').format(raceDate.toLocal());
    }

    return race.date;
  }

  @override
  Widget build(BuildContext context) {
    final isPast = race.isPast;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: isNext
              ? Border.all(color: AppColors.f1Red.withValues(alpha: 0.3), width: 1)
              : null,
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left accent bar
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: isNext
                      ? AppColors.f1Red
                      : isPast
                          ? AppColors.textSecondary.withValues(alpha: 0.3)
                          : AppColors.divider,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ),
              // Round number
              Container(
                width: 48,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    race.round,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isNext
                          ? AppColors.f1Red
                          : isPast
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              // Race info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        race.country,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isPast
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        race.circuitName,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              // Date & status
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (isPast)
                      Icon(
                        Icons.sports_score_rounded,
                        size: 18,
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                      )
                    else if (isNext)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.f1Red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'NEXT',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDateRange(),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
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
