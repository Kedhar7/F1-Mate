import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/widgets/f1_loading.dart';
import 'package:f1_mate/features/schedule/data/models/race_schedule.dart';
import 'package:f1_mate/features/schedule/data/repositories/schedule_repository.dart';
import 'package:f1_mate/features/schedule/presentation/screens/race_detail_screen.dart';
import 'package:f1_mate/features/schedule/presentation/widgets/race_card.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  late String _selectedYear;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _selectedYear = DateTime.now().year.toString();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int? _findNextRaceIndex(List<RaceSchedule> races) {
    final now = DateTime.now();
    for (var i = 0; i < races.length; i++) {
      final raceDate = races[i].raceDateTime;
      if (raceDate != null && raceDate.isAfter(now)) {
        return i;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheduleAsync = ref.watch(scheduleProvider(_selectedYear));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Schedule',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          // Year selector
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<String>(
              offset: const Offset(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (year) {
                setState(() => _selectedYear = year);
              },
              itemBuilder: (context) {
                final currentYear = DateTime.now().year;
                return List.generate(5, (i) {
                  final year = (currentYear - i).toString();
                  return PopupMenuItem(
                    value: year,
                    child: Text(
                      year,
                      style: GoogleFonts.inter(
                        fontWeight: year == _selectedYear
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: year == _selectedYear
                            ? AppColors.f1Red
                            : AppColors.textPrimary,
                      ),
                    ),
                  );
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selectedYear,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: scheduleAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: F1LoadingList(itemCount: 8, itemHeight: 72),
        ),
        error: (error, stack) => _buildError(error),
        data: (races) => _buildRaceList(races),
      ),
    );
  }

  Widget _buildError(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load schedule',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your connection and try again',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () {
                ref.invalidate(scheduleProvider(_selectedYear));
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.f1Red,
              ),
              child: Text(
                'Retry',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRaceList(List<RaceSchedule> races) {
    if (races.isEmpty) {
      return Center(
        child: Text(
          'No races found for $_selectedYear',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final nextRaceIndex = _findNextRaceIndex(races);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: races.length,
      itemBuilder: (context, index) {
        final race = races[index];
        final isNext = index == nextRaceIndex;

        return RaceCard(
          race: race,
          isNext: isNext,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RaceDetailScreen(race: race),
              ),
            );
          },
        );
      },
    );
  }
}
