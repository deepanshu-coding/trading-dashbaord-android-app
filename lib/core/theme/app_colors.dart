import 'package:flutter/material.dart';

/// Brand palette matched to the D.P. Sharma & Co. logo mark:
/// a deep royal-blue gradient panel with white serif type.
/// This is the "Sharma Blue" theme used specifically by EnaLisis Monitor,
/// distinct from the teal enterprise system used elsewhere in EnaLisis
/// products, per an explicit request to match this app to the parent
/// company's brand mark.
class AppColors {
  AppColors._();

  // Core brand blues (sampled from the logo mark)
  static const Color brandBlueDark = Color(0xFF0B2E5C);
  static const Color brandBlue = Color(0xFF1B5FA8);
  static const Color brandBlueLight = Color(0xFF2E7BC9);

  static const List<Color> brandGradient = [brandBlue, brandBlueDark];

  // Surfaces (dark, institutional — data-dense screens read best on dark)
  static const Color background = Color(0xFF0A0E16);
  static const Color surface = Color(0xFF111724);
  static const Color surfaceCard = Color(0xFF141B2A);
  static const Color surfaceCardAlt = Color(0xFF1B2436);
  static const Color divider = Color(0xFF25324A);

  // Text
  static const Color textPrimary = Color(0xFFF3F6FB);
  static const Color textSecondary = Color(0xFF9AA9C2);
  static const Color textMuted = Color(0xFF6B7A93);
  static const Color onBrand = Colors.white;

  // Semantic (PnL, states)
  static const Color profit = Color(0xFF2ECC8F);
  static const Color loss = Color(0xFFE5586B);
  static const Color neutral = Color(0xFF9AA9C2);
  static const Color warning = Color(0xFFE8A33D);

  static Color pnlColor(num value) {
    if (value > 0) return profit;
    if (value < 0) return loss;
    return neutral;
  }
}
