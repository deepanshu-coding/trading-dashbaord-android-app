import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Brand lockup: deep royal-blue rounded panel with "D.P." on line 1 and
/// "Sharma & Co." on line 2, matching the D.P. Sharma & Co. logo mark.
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
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: size * 0.10),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'D.P.',
                style: AppTheme.serif(size: size * 0.30, weight: FontWeight.w700, color: Colors.white),
              ),
              Text(
                'Sharma',
                style: AppTheme.serif(size: size * 0.26, weight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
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
          TextSpan(text: 'D.P. ', style: TextStyle(color: AppColors.brandBlueLight)),
          TextSpan(text: 'Sharma & Co.', style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
