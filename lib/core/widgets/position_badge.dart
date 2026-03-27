import 'package:flutter/material.dart';
import 'package:f1_mate/core/constants/app_colors.dart';

class PositionBadge extends StatelessWidget {
  const PositionBadge({
    super.key,
    required this.position,
    this.size = 28,
  });

  final int position;
  final double size;

  Color get _backgroundColor {
    switch (position) {
      case 1:
        return AppColors.gold;
      case 2:
        return AppColors.silver;
      case 3:
        return AppColors.bronze;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _backgroundColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        position.toString(),
        style: TextStyle(
          fontSize: size * 0.43,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
          height: 1,
        ),
      ),
    );
  }
}
