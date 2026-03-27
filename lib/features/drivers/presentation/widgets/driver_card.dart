import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/features/drivers/data/models/driver_model.dart';

class DriverCard extends StatelessWidget {
  const DriverCard({
    super.key,
    required this.driver,
    required this.onTap,
  });

  final DriverInfo driver;
  final VoidCallback onTap;

  Color get _teamColor {
    if (driver.teamColor != null && driver.teamColor!.isNotEmpty) {
      try {
        final hex = driver.teamColor!.replaceFirst('#', '');
        return Color(int.parse('FF$hex', radix: 16));
      } catch (_) {}
    }
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final teamColor = _teamColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Team color accent bar
              Container(height: 4, color: teamColor),

              // Headshot
              Expanded(
                child: Stack(
                  children: [
                    // Subtle gradient background
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              teamColor.withValues(alpha: 0.08),
                              AppColors.surface,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Driver headshot
                    if (driver.headshotUrl != null &&
                        driver.headshotUrl!.isNotEmpty)
                      Center(
                        child: CachedNetworkImage(
                          imageUrl: driver.headshotUrl!,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const Center(
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 40,
                              color: AppColors.divider,
                            ),
                          ),
                          errorWidget: (context, url, error) => const Center(
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 40,
                              color: AppColors.divider,
                            ),
                          ),
                        ),
                      )
                    else
                      const Center(
                        child: Icon(
                          Icons.person_outline_rounded,
                          size: 40,
                          color: AppColors.divider,
                        ),
                      ),

                    // Driver number watermark
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Text(
                        driver.driverNumber ?? driver.permanentNumber,
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: teamColor.withValues(alpha: 0.15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Driver info
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.givenName,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      driver.familyName,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      driver.teamName ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: teamColor,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
