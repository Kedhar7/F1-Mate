import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/core/widgets/position_badge.dart';
import 'package:f1_mate/features/standings/data/models/standing_models.dart';
import 'package:f1_mate/features/standings/data/repositories/standings_repository.dart';

class StandingsPreview extends ConsumerWidget {
  const StandingsPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = DateTime.now().year.toString();
    final standingsAsync = ref.watch(driverStandingsProvider(year));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Standings', style: AppTextStyles.title),
            GestureDetector(
              onTap: () => context.go('/standings'),
              child: Text(
                'View All',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.f1Red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Horizontal scroll of top 5 drivers
        SizedBox(
          height: 100,
          child: standingsAsync.when(
            loading: () => const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.f1Red,
                ),
              ),
            ),
            error: (error, _) => Center(
              child: Text(
                'Could not load standings',
                style: AppTextStyles.caption,
              ),
            ),
            data: (standings) {
              final top5 = standings.take(5).toList();
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: top5.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return _DriverChip(standing: top5[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DriverChip extends StatelessWidget {
  const _DriverChip({required this.standing});

  final DriverStanding standing;

  @override
  Widget build(BuildContext context) {
    final teamColor = AppColors.teamColor(standing.constructorId);
    final pos = int.tryParse(standing.position) ?? 0;

    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Position badge
          PositionBadge(position: pos, size: 24),
          const SizedBox(height: 6),

          // Driver code with team color dot
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: teamColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                standing.driverCode,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),

          // Points
          Text(
            '${standing.points} pts',
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
