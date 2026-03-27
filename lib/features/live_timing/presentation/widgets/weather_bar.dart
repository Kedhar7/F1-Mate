import 'package:flutter/material.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/core/constants/app_text_styles.dart';
import 'package:f1_mate/features/live_timing/data/models/live_models.dart';

class WeatherBar extends StatelessWidget {
  const WeatherBar({
    super.key,
    required this.weather,
  });

  final WeatherData? weather;

  @override
  Widget build(BuildContext context) {
    if (weather == null) return const SizedBox.shrink();

    final w = weather!;
    final isRaining = (w.rainfall ?? 0) > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _WeatherItem(
            icon: Icons.thermostat_rounded,
            label: 'Track',
            value: w.trackTemperature != null
                ? '${w.trackTemperature!.toStringAsFixed(1)}\u00B0C'
                : '--',
          ),
          _WeatherItem(
            icon: Icons.device_thermostat_rounded,
            label: 'Air',
            value: w.airTemperature != null
                ? '${w.airTemperature!.toStringAsFixed(1)}\u00B0C'
                : '--',
          ),
          _WeatherItem(
            icon: Icons.water_drop_outlined,
            label: 'Humidity',
            value: w.humidity != null
                ? '${w.humidity!.toStringAsFixed(0)}%'
                : '--',
          ),
          _WeatherItem(
            icon: Icons.air_rounded,
            label: 'Wind',
            value: w.windSpeed != null
                ? '${w.windSpeed!.toStringAsFixed(1)} m/s'
                : '--',
          ),
          if (isRaining)
            const _WeatherItem(
              icon: Icons.umbrella_rounded,
              label: 'Rain',
              value: 'YES',
              valueColor: AppColors.tireWet,
            ),
        ],
      ),
    );
  }
}

class _WeatherItem extends StatelessWidget {
  const _WeatherItem({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.label.copyWith(fontSize: 8),
        ),
      ],
    );
  }
}
