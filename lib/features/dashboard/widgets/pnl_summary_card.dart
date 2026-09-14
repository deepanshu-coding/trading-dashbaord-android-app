import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class PnlSummaryCard extends StatelessWidget {
  final double totalPnl;
  final double realizedPnl;
  final double unrealizedPnl;

  const PnlSummaryCard({
    super.key,
    required this.totalPnl,
    required this.realizedPnl,
    required this.unrealizedPnl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.brandGradient,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOTAL P&L',
            style: AppTheme.sans(size: 11.5, weight: FontWeight.w700, color: Colors.white70, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.moneySigned(totalPnl),
            style: AppTheme.serif(size: 34, weight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _miniStat('Realized', realizedPnl),
              const SizedBox(width: 22),
              _miniStat('Unrealized', unrealizedPnl),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.sans(size: 11, color: Colors.white70)),
        const SizedBox(height: 2),
        Text(Formatters.moneySigned(value), style: AppTheme.sans(size: 14, weight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}
