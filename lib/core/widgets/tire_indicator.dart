import 'package:flutter/material.dart';
import 'package:f1_mate/core/constants/app_colors.dart';

class TireIndicator extends StatelessWidget {
  const TireIndicator({
    super.key,
    required this.compound,
  });

  final String compound;

  String get _abbreviation {
    switch (compound.toUpperCase()) {
      case 'SOFT':
        return 'S';
      case 'MEDIUM':
        return 'M';
      case 'HARD':
        return 'H';
      case 'INTERMEDIATE':
        return 'I';
      case 'WET':
        return 'W';
      default:
        return '?';
    }
  }

  Color get _backgroundColor {
    switch (compound.toUpperCase()) {
      case 'SOFT':
        return AppColors.tireSoft;
      case 'MEDIUM':
        return AppColors.tireMedium;
      case 'HARD':
        return AppColors.tireHard;
      case 'INTERMEDIATE':
        return AppColors.tireIntermediate;
      case 'WET':
        return AppColors.tireWet;
      default:
        return AppColors.textSecondary;
    }
  }

  Color get _textColor {
    if (compound.toUpperCase() == 'HARD') {
      return AppColors.textPrimary;
    }
    return AppColors.white;
  }

  @override
  Widget build(BuildContext context) {
    final isHard = compound.toUpperCase() == 'HARD';

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: _backgroundColor,
        shape: BoxShape.circle,
        border: isHard
            ? Border.all(color: AppColors.textSecondary, width: 1)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        _abbreviation,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _textColor,
          height: 1,
        ),
      ),
    );
  }
}
