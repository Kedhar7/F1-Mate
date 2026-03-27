import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/core/widgets/f1_loading.dart';
import 'package:f1_mate/core/widgets/f1_error_widget.dart';
import 'package:f1_mate/features/live_timing/providers/live_timing_provider.dart';
import 'package:f1_mate/features/live_timing/presentation/widgets/timing_tower.dart';
import 'package:f1_mate/features/live_timing/presentation/widgets/tire_strategy_view.dart';
import 'package:f1_mate/features/live_timing/presentation/widgets/race_control_feed.dart';
import 'package:f1_mate/features/live_timing/presentation/widgets/weather_bar.dart';

class LiveTimingScreen extends ConsumerStatefulWidget {
  const LiveTimingScreen({super.key});

  @override
  ConsumerState<LiveTimingScreen> createState() => _LiveTimingScreenState();
}

class _LiveTimingScreenState extends ConsumerState<LiveTimingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(liveSessionProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Live Timing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 22),
            onPressed: () => ref.invalidate(liveSessionProvider),
          ),
        ],
      ),
      body: sessionAsync.when(
        loading: () => const Center(
          child: F1LoadingList(itemCount: 10, itemHeight: 48),
        ),
        error: (err, _) => F1ErrorWidget(
          message: 'Could not load session data.\n$err',
          onRetry: () => ref.invalidate(liveSessionProvider),
        ),
        data: (session) {
          if (session == null) {
            return _NoSessionView();
          }
          return _LiveSessionView(
            sessionKey: session.sessionKey,
            sessionName: session.sessionName,
            circuitName: session.circuitShortName,
            countryName: session.countryName,
            tabController: _tabController,
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// No session placeholder
// ---------------------------------------------------------------------------

class _NoSessionView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_off_outlined,
              size: 56,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No Live Session',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 8),
            Text(
              'There is no active session right now.\nCheck back during a race weekend.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Active session view
// ---------------------------------------------------------------------------

class _LiveSessionView extends ConsumerWidget {
  const _LiveSessionView({
    required this.sessionKey,
    required this.sessionName,
    required this.circuitName,
    required this.countryName,
    required this.tabController,
  });

  final int sessionKey;
  final String sessionName;
  final String circuitName;
  final String countryName;
  final TabController tabController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timingState = ref.watch(liveTimingNotifierProvider(sessionKey));
    final driversAsync = ref.watch(liveDriversProvider(sessionKey));

    return Column(
      children: [
        // Session header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.surface,
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sessionName,
                      style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                    ),
                    Text(
                      '$circuitName \u2022 $countryName',
                      style: AppTextStyles.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (timingState.isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.f1Red,
                  ),
                ),
            ],
          ),
        ),

        // Tab bar
        Container(
          color: AppColors.surface,
          child: TabBar(
            controller: tabController,
            labelColor: AppColors.f1Red,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.f1Red,
            indicatorWeight: 2,
            labelStyle: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: AppTextStyles.caption.copyWith(
              fontSize: 12,
            ),
            tabs: const [
              Tab(text: 'Timing'),
              Tab(text: 'Strategy'),
              Tab(text: 'Race Control'),
            ],
          ),
        ),

        // Tab content
        Expanded(
          child: driversAsync.when(
            loading: () => const Center(
              child: F1LoadingList(itemCount: 8, itemHeight: 48),
            ),
            error: (err, _) => F1ErrorWidget(
              message: 'Could not load drivers.',
              onRetry: () => ref.invalidate(liveDriversProvider(sessionKey)),
            ),
            data: (drivers) {
              return TabBarView(
                controller: tabController,
                children: [
                  // Timing tower
                  RefreshIndicator(
                    color: AppColors.f1Red,
                    onRefresh: () async {
                      ref
                          .read(liveTimingNotifierProvider(sessionKey).notifier)
                          .refresh();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: TimingTower(
                        state: timingState,
                        drivers: drivers,
                      ),
                    ),
                  ),

                  // Tire strategy
                  TireStrategyView(
                    stints: timingState.stints,
                    drivers: drivers,
                    positions: timingState.positions,
                  ),

                  // Race control feed
                  RaceControlFeed(messages: timingState.raceControl),
                ],
              );
            },
          ),
        ),

        // Weather bar at bottom
        WeatherBar(weather: timingState.weather),
      ],
    );
  }
}
