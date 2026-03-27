import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/core/widgets/countdown_timer.dart';
import 'package:f1_mate/core/widgets/f1_card.dart';
import 'package:f1_mate/features/home/providers/home_provider.dart';

class NextRaceCard extends ConsumerWidget {
  const NextRaceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextRaceAsync = ref.watch(homeNextRaceProvider);

    return nextRaceAsync.when(
      loading: () => const _LoadingCard(),
      error: (error, _) => _ErrorCard(message: error.toString()),
      data: (race) {
        if (race == null) {
          return const _ErrorCard(message: 'No upcoming races');
        }

        final raceDateTime = race.raceDateTime;
        final dateFormatted = raceDateTime != null
            ? DateFormat('EEEE, d MMMM yyyy').format(raceDateTime.toLocal())
            : race.date;
        final timeFormatted = raceDateTime != null
            ? DateFormat('HH:mm').format(raceDateTime.toLocal())
            : '';

        return F1Card(
          onTap: () => context.go('/schedule/${race.round}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Red accent line
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.f1Red,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // "NEXT RACE" label
                    Text(
                      'NEXT RACE',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.f1Red,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Race name
                    Text(
                      race.raceName,
                      style: AppTextStyles.headline.copyWith(
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Circuit + Country
                    Text(
                      '${race.circuitName} - ${race.country}',
                      style: AppTextStyles.caption.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 16),

                    // Countdown
                    if (raceDateTime != null) ...[
                      Center(
                        child: CountdownTimer(targetDate: raceDateTime),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Race date/time row
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.flag_outlined,
                            size: 18,
                            color: AppColors.f1Red,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Race',
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            dateFormatted,
                            style: AppTextStyles.caption,
                          ),
                          if (timeFormatted.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              timeFormatted,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return F1Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.f1Red.withValues(alpha: 0.3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.f1Red,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return F1Card(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          message,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
