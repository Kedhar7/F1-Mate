import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/widgets/f1_loading.dart';
import 'package:f1_mate/core/widgets/f1_error_widget.dart';
import 'package:f1_mate/features/results/data/repositories/results_repository.dart';
import 'package:f1_mate/features/results/presentation/widgets/result_row.dart';

class RaceResultScreen extends ConsumerStatefulWidget {
  const RaceResultScreen({
    super.key,
    required this.year,
    required this.round,
    required this.raceName,
  });

  final String year;
  final String round;
  final String raceName;

  @override
  ConsumerState<RaceResultScreen> createState() => _RaceResultScreenState();
}

class _RaceResultScreenState extends ConsumerState<RaceResultScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              widget.raceName,
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${widget.year} - Round ${widget.round}',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.divider, width: 0.5),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelStyle: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              labelColor: AppColors.f1Red,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.f1Red,
              indicatorWeight: 2.5,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: const [
                Tab(text: 'Race'),
                Tab(text: 'Qualifying'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _RaceTab(year: widget.year, round: widget.round),
          _QualifyingTab(year: widget.year, round: widget.round),
        ],
      ),
    );
  }
}

class _RaceTab extends ConsumerWidget {
  const _RaceTab({required this.year, required this.round});

  final String year;
  final String round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync =
        ref.watch(raceResultsProvider((year: year, round: round)));

    return resultsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: F1LoadingList(itemCount: 10, itemHeight: 72),
      ),
      error: (error, _) => F1ErrorWidget(
        message: 'Failed to load race results.\n${error.toString()}',
        onRetry: () =>
            ref.invalidate(raceResultsProvider((year: year, round: round))),
      ),
      data: (results) {
        if (results.isEmpty) {
          return Center(
            child: Text(
              'No race results available.',
              style: GoogleFonts.inter(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: results.length,
          itemBuilder: (context, index) {
            return RaceResultRow(result: results[index]);
          },
        );
      },
    );
  }
}

class _QualifyingTab extends ConsumerWidget {
  const _QualifyingTab({required this.year, required this.round});

  final String year;
  final String round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync =
        ref.watch(qualifyingResultsProvider((year: year, round: round)));

    return resultsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: F1LoadingList(itemCount: 10, itemHeight: 72),
      ),
      error: (error, _) => F1ErrorWidget(
        message: 'Failed to load qualifying results.\n${error.toString()}',
        onRetry: () => ref.invalidate(
            qualifyingResultsProvider((year: year, round: round))),
      ),
      data: (results) {
        if (results.isEmpty) {
          return Center(
            child: Text(
              'No qualifying results available.',
              style: GoogleFonts.inter(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: results.length,
          itemBuilder: (context, index) {
            return QualifyingResultRow(result: results[index]);
          },
        );
      },
    );
  }
}
