import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/features/home/providers/home_provider.dart';
import 'package:f1_mate/features/home/presentation/widgets/live_session_banner.dart';
import 'package:f1_mate/features/home/presentation/widgets/next_race_card.dart';
import 'package:f1_mate/features/home/presentation/widgets/standings_preview.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLive = ref.watch(homeLiveSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'F1 Mate',
          style: AppTextStyles.headline.copyWith(
            color: AppColors.f1Red,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: RefreshIndicator(
        color: AppColors.f1Red,
        onRefresh: () async {
          ref.invalidate(homeNextRaceProvider);
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            // Live session banner (conditional)
            if (isLive) ...[
              const LiveSessionBanner(),
              const SizedBox(height: 16),
            ],

            // Next race card
            const NextRaceCard(),
            const SizedBox(height: 24),

            // Standings preview
            const StandingsPreview(),
            const SizedBox(height: 24),

            // Recent results section header
            Text(
              'Recent',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 12),

            // Placeholder for recent results
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'Recent results will appear here',
                  style: AppTextStyles.caption,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
