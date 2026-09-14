import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Full brand lockup: a rounded blue-gradient panel with "EnaLisis" set in
/// the same bold serif style and white-on-blue treatment as the D.P.
/// Sharma & Co. mark, so the two brands read as one family on the splash
/// screen.
class EnalisisLogoMark extends StatelessWidget {
  final double size;

  const EnalisisLogoMark({super.key, this.size = 140});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.brandGradient,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandBlue.withOpacity(0.45),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'D.P Sharma & Co.',
        style: AppTheme.serif(size: size * 0.52, weight: FontWeight.w800, color: Colors.white),
      ),
    );
  }
}

/// Compact horizontal wordmark for app bars and the settings screen.
class EnalisisWordmark extends StatelessWidget {
  final double fontSize;
  final Color color;

  const EnalisisWordmark({super.key, this.fontSize = 20, this.color = AppColors.textPrimary});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTheme.serif(size: fontSize, weight: FontWeight.w700, color: color),
        children: [
          TextSpan(text: 'D.P Sharma', style: TextStyle(color: AppColors.brandBlueLight)),
          TextSpan(text: '& Co.', style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
