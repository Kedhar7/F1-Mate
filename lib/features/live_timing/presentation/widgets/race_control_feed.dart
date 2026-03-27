import 'package:flutter/material.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/features/live_timing/data/models/live_models.dart';

class RaceControlFeed extends StatelessWidget {
  const RaceControlFeed({
    super.key,
    required this.messages,
  });

  final List<RaceControlMessage> messages;

  Color _flagColor(String? flag) {
    if (flag == null) return AppColors.textSecondary;
    switch (flag.toUpperCase()) {
      case 'YELLOW':
        return AppColors.warning;
      case 'DOUBLE YELLOW':
        return AppColors.warning;
      case 'RED':
        return AppColors.error;
      case 'GREEN':
        return AppColors.success;
      case 'CHEQUERED':
      case 'CHECKERED':
        return AppColors.textPrimary;
      case 'BLUE':
        return const Color(0xFF007AFF);
      case 'BLACK AND WHITE':
        return AppColors.textPrimary;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _flagIcon(String? flag) {
    if (flag == null) return Icons.info_outline_rounded;
    switch (flag.toUpperCase()) {
      case 'YELLOW':
      case 'DOUBLE YELLOW':
        return Icons.warning_amber_rounded;
      case 'RED':
        return Icons.flag_rounded;
      case 'GREEN':
        return Icons.check_circle_outline_rounded;
      case 'CHEQUERED':
      case 'CHECKERED':
        return Icons.sports_score_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  String _formatTimestamp(String dateStr) {
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return '';
    final local = dt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}:'
        '${local.second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No race control messages yet.',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    // Show newest first.
    final reversed = messages.reversed.toList();

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      itemCount: reversed.length,
      separatorBuilder: (_, __) => const SizedBox(height: 2),
      itemBuilder: (context, index) {
        final msg = reversed[index];
        final color = _flagColor(msg.flag);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(color: color, width: 3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_flagIcon(msg.flag), size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      msg.message,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatTimestamp(msg.date),
                      style: AppTextStyles.label.copyWith(fontSize: 9),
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
