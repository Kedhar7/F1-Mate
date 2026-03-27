import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/widgets/f1_loading.dart';
import 'package:f1_mate/core/widgets/team_color_bar.dart';
import 'package:f1_mate/features/standings/data/models/standing_models.dart';
import 'package:f1_mate/features/standings/data/repositories/standings_repository.dart';

class StandingsScreen extends ConsumerStatefulWidget {
  const StandingsScreen({super.key});

  @override
  ConsumerState<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends ConsumerState<StandingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String _selectedYear;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _selectedYear = DateTime.now().year.toString();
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
        elevation: 0,
        title: Text(
          'Standings',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.f1Red,
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: AppColors.f1Red,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Drivers'),
            Tab(text: 'Constructors'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _DriverStandingsTab(year: _selectedYear),
          _ConstructorStandingsTab(year: _selectedYear),
        ],
      ),
    );
  }
}

// --- Driver Standings Tab ---

class _DriverStandingsTab extends ConsumerWidget {
  const _DriverStandingsTab({required this.year});

  final String year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standingsAsync = ref.watch(driverStandingsProvider(year));

    return standingsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: F1LoadingList(itemCount: 10, itemHeight: 60),
      ),
      error: (error, stack) => _buildError(context, ref, error),
      data: (standings) => _buildList(standings),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object error) {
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
              'Failed to load standings',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => ref.invalidate(driverStandingsProvider(year)),
              style: TextButton.styleFrom(foregroundColor: AppColors.f1Red),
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

  Widget _buildList(List<DriverStanding> standings) {
    if (standings.isEmpty) {
      return Center(
        child: Text(
          'No driver standings available',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final leaderPoints = double.tryParse(standings.first.points) ?? 1;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: standings.length,
      itemBuilder: (context, index) {
        final standing = standings[index];
        return _DriverStandingRow(
          standing: standing,
          leaderPoints: leaderPoints,
        );
      },
    );
  }
}

class _DriverStandingRow extends StatelessWidget {
  const _DriverStandingRow({
    required this.standing,
    required this.leaderPoints,
  });

  final DriverStanding standing;
  final double leaderPoints;

  Color _positionColor(String pos) {
    switch (pos) {
      case '1':
        return AppColors.gold;
      case '2':
        return AppColors.silver;
      case '3':
        return AppColors.bronze;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = double.tryParse(standing.points) ?? 0;
    final progress = leaderPoints > 0 ? points / leaderPoints : 0.0;
    final teamColor = AppColors.teamColor(standing.constructorId);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Position
          SizedBox(
            width: 28,
            child: Text(
              standing.position,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _positionColor(standing.position),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Team color bar
          SizedBox(
            height: 36,
            child: TeamColorBar(color: teamColor),
          ),
          const SizedBox(width: 10),
          // Name & team
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      standing.givenName,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      standing.familyName.toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (standing.driverCode.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        standing.driverCode,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                // Points bar
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: AppColors.divider,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            teamColor.withValues(alpha: 0.7),
                          ),
                          minHeight: 3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Points & wins
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${standing.points} pts',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (int.tryParse(standing.wins) != null &&
                  int.parse(standing.wins) > 0)
                Text(
                  '${standing.wins} ${int.parse(standing.wins) == 1 ? 'win' : 'wins'}',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Constructor Standings Tab ---

class _ConstructorStandingsTab extends ConsumerWidget {
  const _ConstructorStandingsTab({required this.year});

  final String year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standingsAsync = ref.watch(constructorStandingsProvider(year));

    return standingsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: F1LoadingList(itemCount: 10, itemHeight: 60),
      ),
      error: (error, stack) => _buildError(context, ref, error),
      data: (standings) => _buildList(standings),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object error) {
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
              'Failed to load standings',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () =>
                  ref.invalidate(constructorStandingsProvider(year)),
              style: TextButton.styleFrom(foregroundColor: AppColors.f1Red),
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

  Widget _buildList(List<ConstructorStanding> standings) {
    if (standings.isEmpty) {
      return Center(
        child: Text(
          'No constructor standings available',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final leaderPoints = double.tryParse(standings.first.points) ?? 1;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: standings.length,
      itemBuilder: (context, index) {
        final standing = standings[index];
        return _ConstructorStandingRow(
          standing: standing,
          leaderPoints: leaderPoints,
        );
      },
    );
  }
}

class _ConstructorStandingRow extends StatelessWidget {
  const _ConstructorStandingRow({
    required this.standing,
    required this.leaderPoints,
  });

  final ConstructorStanding standing;
  final double leaderPoints;

  Color _positionColor(String pos) {
    switch (pos) {
      case '1':
        return AppColors.gold;
      case '2':
        return AppColors.silver;
      case '3':
        return AppColors.bronze;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = double.tryParse(standing.points) ?? 0;
    final progress = leaderPoints > 0 ? points / leaderPoints : 0.0;
    final teamColor = AppColors.teamColor(standing.constructorId);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Position
          SizedBox(
            width: 28,
            child: Text(
              standing.position,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _positionColor(standing.position),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Team color bar
          SizedBox(
            height: 40,
            child: TeamColorBar(color: teamColor),
          ),
          const SizedBox(width: 10),
          // Name & progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  standing.name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.divider,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      teamColor.withValues(alpha: 0.7),
                    ),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Points & wins
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${standing.points} pts',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (int.tryParse(standing.wins) != null &&
                  int.parse(standing.wins) > 0)
                Text(
                  '${standing.wins} ${int.parse(standing.wins) == 1 ? 'win' : 'wins'}',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
