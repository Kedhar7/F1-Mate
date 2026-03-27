import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/features/schedule/data/models/race_schedule.dart';

class RaceDetailScreen extends StatelessWidget {
  const RaceDetailScreen({super.key, required this.race});

  final RaceSchedule race;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Round ${race.round}',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 8),
            _buildSessionsList(),
            const SizedBox(height: 8),
            _buildCircuitInfo(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            race.raceName,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.f1Red,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${race.circuitName}, ${race.locality}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.flag_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                race.country,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsList() {
    final sessions = <_SessionInfo>[];

    if (race.firstPractice != null) {
      sessions.add(_SessionInfo('Practice 1', race.firstPractice!));
    }
    if (race.secondPractice != null) {
      sessions.add(_SessionInfo('Practice 2', race.secondPractice!));
    }
    if (race.thirdPractice != null) {
      sessions.add(_SessionInfo('Practice 3', race.thirdPractice!));
    }
    if (race.qualifying != null) {
      sessions.add(_SessionInfo('Qualifying', race.qualifying!));
    }
    if (race.sprint != null) {
      sessions.add(_SessionInfo('Sprint', race.sprint!));
    }

    // Add the main race
    sessions.add(_SessionInfo(
      'Race',
      SessionTime(date: race.date, time: race.time),
      isRace: true,
    ));

    // Sort by date/time
    sessions.sort((a, b) {
      final aDate = a.session.dateTime;
      final bDate = b.session.dateTime;
      if (aDate == null || bDate == null) return 0;
      return aDate.compareTo(bDate);
    });

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text(
              'Weekend Schedule',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          ...sessions.map((info) => _buildSessionRow(info)),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSessionRow(_SessionInfo info) {
    final dt = info.session.dateTime?.toLocal();
    final isPast = dt != null && dt.isBefore(DateTime.now());

    final dateStr = dt != null ? DateFormat('EEE, MMM d').format(dt) : info.session.date;
    final timeStr = dt != null ? DateFormat('HH:mm').format(dt) : info.session.time;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.divider.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Session indicator
          Container(
            width: 4,
            height: 28,
            decoration: BoxDecoration(
              color: info.isRace
                  ? AppColors.f1Red
                  : isPast
                      ? AppColors.textSecondary.withValues(alpha: 0.3)
                      : AppColors.f1Red.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          // Session name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: info.isRace ? FontWeight.w700 : FontWeight.w500,
                    color: isPast
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  dateStr,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Time
          Text(
            timeStr,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isPast
                  ? AppColors.textSecondary
                  : info.isRace
                      ? AppColors.f1Red
                      : AppColors.textPrimary,
            ),
          ),
          if (isPast) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.check_circle_rounded,
              size: 16,
              color: AppColors.success.withValues(alpha: 0.6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCircuitInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Circuit',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.route_outlined, 'Circuit', race.circuitName),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.place_outlined, 'Location',
              '${race.locality}, ${race.country}'),
          if (race.latitude != null && race.longitude != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.explore_outlined,
              'Coordinates',
              '${race.latitude!.toStringAsFixed(4)}, ${race.longitude!.toStringAsFixed(4)}',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _SessionInfo {
  final String name;
  final SessionTime session;
  final bool isRace;

  _SessionInfo(this.name, this.session, {this.isRace = false});
}
