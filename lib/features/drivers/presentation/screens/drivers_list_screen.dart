import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/widgets/f1_loading.dart';
import 'package:f1_mate/core/widgets/f1_error_widget.dart';
import 'package:f1_mate/features/drivers/data/repositories/driver_repository.dart';
import 'package:f1_mate/features/drivers/presentation/screens/driver_profile_screen.dart';
import 'package:f1_mate/features/drivers/presentation/widgets/driver_card.dart';

class DriversListScreen extends ConsumerWidget {
  const DriversListScreen({super.key, this.year});

  final String? year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentYear = year ?? DateTime.now().year.toString();
    final driversAsync = ref.watch(driversProvider(currentYear));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Drivers',
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 0.5,
            color: AppColors.divider,
          ),
        ),
      ),
      body: driversAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: F1LoadingList(itemCount: 8, itemHeight: 180),
        ),
        error: (error, _) => F1ErrorWidget(
          message: 'Failed to load drivers.\n${error.toString()}',
          onRetry: () => ref.invalidate(driversProvider(currentYear)),
        ),
        data: (drivers) {
          if (drivers.isEmpty) {
            return Center(
              child: Text(
                'No drivers found.',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: drivers.length,
            itemBuilder: (context, index) {
              final driver = drivers[index];
              return DriverCard(
                driver: driver,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DriverProfileScreen(
                        driver: driver,
                        year: currentYear,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
