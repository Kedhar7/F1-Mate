import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/features/drivers/data/models/driver_model.dart';

class DriverProfileScreen extends ConsumerWidget {
  const DriverProfileScreen({
    super.key,
    required this.driver,
    required this.year,
  });

  final DriverInfo driver;
  final String year;

  Color _teamColor() {
    if (driver.teamColor != null && driver.teamColor!.isNotEmpty) {
      try {
        final hex = driver.teamColor!.replaceFirst('#', '');
        return Color(int.parse('FF$hex', radix: 16));
      } catch (_) {}
    }
    return AppColors.textSecondary;
  }

  String _formatDateOfBirth(String dob) {
    try {
      final date = DateTime.parse(dob);
      return DateFormat('d MMMM yyyy').format(date);
    } catch (_) {
      return dob;
    }
  }

  int? _calculateAge(String dob) {
    try {
      final date = DateTime.parse(dob);
      final now = DateTime.now();
      int age = now.year - date.year;
      if (now.month < date.month ||
          (now.month == date.month && now.day < date.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamColor = _teamColor();
    final age = _calculateAge(driver.dateOfBirth);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: teamColor,
            iconTheme: const IconThemeData(color: AppColors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Team color gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          teamColor,
                          teamColor.withValues(alpha: 0.7),
                          AppColors.black.withValues(alpha: 0.3),
                        ],
                      ),
                    ),
                  ),

                  // Driver number watermark
                  Positioned(
                    right: -20,
                    top: 40,
                    child: Text(
                      driver.driverNumber ?? driver.permanentNumber,
                      style: GoogleFonts.inter(
                        fontSize: 160,
                        fontWeight: FontWeight.w900,
                        color: AppColors.white.withValues(alpha: 0.1),
                        height: 1,
                      ),
                    ),
                  ),

                  // Driver headshot
                  if (driver.headshotUrl != null &&
                      driver.headshotUrl!.isNotEmpty)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SizedBox(
                          height: 220,
                          child: CachedNetworkImage(
                            imageUrl: driver.headshotUrl!,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => const SizedBox.shrink(),
                            errorWidget: (context, url, error) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),

                  // Gradient overlay at bottom for readability
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppColors.black.withValues(alpha: 0.3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Driver info content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driver.givenName,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              driver.familyName,
                              style: GoogleFonts.inter(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (driver.teamName != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: teamColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  driver.teamName!,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: teamColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Driver number
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: teamColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: teamColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          driver.driverNumber ?? driver.permanentNumber,
                          style: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Stats grid
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _StatRow(
                          icon: Icons.flag_outlined,
                          label: 'Nationality',
                          value: driver.nationality,
                        ),
                        const Divider(
                            height: 1, color: AppColors.divider, indent: 52),
                        _StatRow(
                          icon: Icons.cake_outlined,
                          label: 'Date of Birth',
                          value: _formatDateOfBirth(driver.dateOfBirth),
                          trailing: age != null ? '$age years' : null,
                        ),
                        const Divider(
                            height: 1, color: AppColors.divider, indent: 52),
                        _StatRow(
                          icon: Icons.tag_rounded,
                          label: 'Number',
                          value: driver.driverNumber ?? driver.permanentNumber,
                        ),
                        const Divider(
                            height: 1, color: AppColors.divider, indent: 52),
                        _StatRow(
                          icon: Icons.code_rounded,
                          label: 'Code',
                          value: driver.code,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (trailing != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                trailing!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
