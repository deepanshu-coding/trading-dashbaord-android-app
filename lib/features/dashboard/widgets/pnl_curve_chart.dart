import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Cumulative realized PnL after each closed trade, in chronological
/// order — the classic "equity curve". Line color reflects whether the
/// curve is currently above (profit) or below (loss) zero.
class PnlCurveChart extends StatelessWidget {
  final List<double> equityCurve;

  const PnlCurveChart({super.key, required this.equityCurve});

  @override
  Widget build(BuildContext context) {
    if (equityCurve.length < 2) {
      return const Center(
        child: Text('Not enough closed trades yet to draw a curve.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    final spots = <FlSpot>[
      const FlSpot(0, 0),
      for (var i = 0; i < equityCurve.length; i++) FlSpot((i + 1).toDouble(), equityCurve[i]),
    ];
    final last = equityCurve.last;
    final lineColor = AppColors.pnlColor(last);
    final minY = [0.0, ...equityCurve].reduce((a, b) => a < b ? a : b);
    final maxY = [0.0, ...equityCurve].reduce((a, b) => a > b ? a : b);
    final pad = ((maxY - minY).abs() * 0.15).clamp(1.0, double.infinity);

    return LineChart(
      LineChartData(
        minY: minY - pad,
        maxY: maxY + pad,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.surfaceCardAlt,
            getTooltipItems: (spots) => spots
                .map((s) => LineTooltipItem(
                      '\$${s.y.toStringAsFixed(2)}',
                      const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 12),
                    ))
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.18,
            color: lineColor,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [lineColor.withOpacity(0.28), lineColor.withOpacity(0.0)],
              ),
            ),
          ),
        ],
        extraLinesData: ExtraLinesData(horizontalLines: [
          HorizontalLine(y: 0, color: AppColors.divider, strokeWidth: 1),
        ]),
      ),
    );
  }
}
