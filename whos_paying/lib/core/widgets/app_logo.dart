import 'package:flutter/material.dart';
import '../constants.dart';

class AppLogo extends StatelessWidget {
  final double fontSize;

  const AppLogo({
    super.key,
    this.fontSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '💸 WhosPaying',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: AppColors.textLight,
        shadows: [
          Shadow(
            color: AppColors.textDark.withValues(alpha: 0.5),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
