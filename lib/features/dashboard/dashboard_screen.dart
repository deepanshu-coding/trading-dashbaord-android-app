import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/dashboard_metrics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../onboarding/api_setup_screen.dart';
import 'widgets/pnl_curve_chart.dart';
import 'widgets/pnl_summary_card.dart';
import 'widgets/stat_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(dashboardDataProvider);

    return RefreshIndicator(
      color: AppColors.brandBlueLight,
      onRefresh: () async => ref.invalidate(dashboardDataProvider),
      child: dataAsync.when(
        loading: () => const LoadingView(message: 'Pulling fills & positions from Delta…'),
        error: (err, _) => ListView(
          children: [
            SizedBox(
              height: 480,
              child: ErrorView(
                error: err,
                onRetry: () => ref.invalidate(dashboardDataProvider),
                onOpenSettings: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ApiSetupScreen()),
                ),
              ),
            ),
          ],
        ),
        data: (data) => _DashboardContent(metrics: data.metrics),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardMetrics metrics;

  const _DashboardContent({required this.metrics});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        PnlSummaryCard(
          totalPnl: metrics.totalPnl,
          realizedPnl: metrics.totalRealizedPnl,
          unrealizedPnl: metrics.openUnrealizedPnl,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'TODAY',
                value: Formatters.moneySigned(metrics.todayPnl),
                valueColor: AppColors.pnlColor(metrics.todayPnl),
                icon: Icons.today_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                label: 'THIS WEEK',
                value: Formatters.moneySigned(metrics.thisWeekPnl),
                valueColor: AppColors.pnlColor(metrics.thisWeekPnl),
                icon: Icons.calendar_view_week_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _sectionTitle('Equity Curve'),
        const SizedBox(height: 10),
        Container(
          height: 190,
          padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: PnlCurveChart(equityCurve: metrics.equityCurve),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Performance'),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            StatTile(label: 'WIN RATE', value: Formatters.percent(metrics.winRate), icon: Icons.emoji_events_outlined),
            StatTile(
              label: 'TOTAL TRADES',
              value: '${metrics.totalTrades}',
              icon: Icons.swap_horiz_rounded,
            ),
            StatTile(
              label: 'AVG WIN / TRADE',
              value: Formatters.money(metrics.avgWin),
              valueColor: AppColors.profit,
              icon: Icons.trending_up_rounded,
            ),
            StatTile(
              label: 'AVG LOSS / TRADE',
              value: Formatters.money(metrics.avgLoss),
              valueColor: AppColors.loss,
              icon: Icons.trending_down_rounded,
            ),
            StatTile(
              label: 'AVG HOLDING TIME',
              value: Formatters.duration(metrics.avgHoldingTime),
              icon: Icons.hourglass_bottom_rounded,
            ),
            StatTile(
              label: 'PROFIT FACTOR',
              value: metrics.profitFactor.isInfinite ? '∞' : metrics.profitFactor.toStringAsFixed(2),
              icon: Icons.speed_rounded,
            ),
            StatTile(
              label: 'BEST TRADE',
              value: Formatters.moneySigned(metrics.bestTrade),
              valueColor: AppColors.profit,
              icon: Icons.arrow_upward_rounded,
            ),
            StatTile(
              label: 'WORST TRADE',
              value: Formatters.moneySigned(metrics.worstTrade),
              valueColor: AppColors.loss,
              icon: Icons.arrow_downward_rounded,
            ),
          ],
        ),
        const SizedBox(height: 12),
        StatTile(
          label: 'TOTAL COMMISSION PAID',
          value: Formatters.money(metrics.totalCommission),
          icon: Icons.receipt_outlined,
        ),
        const SizedBox(height: 20),
        _sectionTitle('Daily P&L (last 14 sessions)'),
        const SizedBox(height: 10),
        Container(
          height: 170,
          padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: _DailyPnlBarChart(daily: metrics.dailyPnl.length > 14
              ? metrics.dailyPnl.sublist(metrics.dailyPnl.length - 14)
              : metrics.dailyPnl),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Weekly P&L (last 8 weeks)'),
        const SizedBox(height: 10),
        Container(
          height: 170,
          padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: _WeeklyPnlBarChart(weekly: metrics.weeklyPnl.length > 8
              ? metrics.weeklyPnl.sublist(metrics.weeklyPnl.length - 8)
              : metrics.weeklyPnl),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Win vs Loss'),
        const SizedBox(height: 10),
        _WinLossBar(wins: metrics.winCount, losses: metrics.lossCount, breakeven: metrics.breakevenCount),
      ],
    );
  }

  Widget _sectionTitle(String text) => Text(text, style: AppTheme.serif(size: 16, weight: FontWeight.w700));
}

class _DailyPnlBarChart extends StatelessWidget {
  final List daily; // List<DailyPnl>

  const _DailyPnlBarChart({required this.daily});

  @override
  Widget build(BuildContext context) {
    if (daily.isEmpty) {
      return const Center(child: Text('No closed trades yet.', style: TextStyle(color: AppColors.textMuted)));
    }
    return BarChart(
      BarChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= daily.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(Formatters.dateShort(daily[i].date),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < daily.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: daily[i].pnl,
                color: AppColors.pnlColor(daily[i].pnl),
                width: 12,
                borderRadius: BorderRadius.circular(4),
              ),
            ]),
        ],
      ),
    );
  }
}

class _WeeklyPnlBarChart extends StatelessWidget {
  final List weekly; // List<WeeklyPnl>

  const _WeeklyPnlBarChart({required this.weekly});

  @override
  Widget build(BuildContext context) {
    if (weekly.isEmpty) {
      return const Center(child: Text('No closed trades yet.', style: TextStyle(color: AppColors.textMuted)));
    }
    return BarChart(
      BarChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= weekly.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(Formatters.dateShort(weekly[i].weekStart),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < weekly.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: weekly[i].pnl,
                color: AppColors.pnlColor(weekly[i].pnl),
                width: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            ]),
        ],
      ),
    );
  }
}

class _WinLossBar extends StatelessWidget {
  final int wins;
  final int losses;
  final int breakeven;

  const _WinLossBar({required this.wins, required this.losses, required this.breakeven});

  @override
  Widget build(BuildContext context) {
    final total = (wins + losses + breakeven).clamp(1, 1 << 30);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  Expanded(flex: wins, child: Container(color: AppColors.profit)),
                  Expanded(flex: losses, child: Container(color: AppColors.loss)),
                  Expanded(flex: breakeven == 0 ? 1 : breakeven, child: Container(color: breakeven == 0 ? Colors.transparent : AppColors.neutral)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _legend('Wins', wins, total, AppColors.profit),
              _legend('Losses', losses, total, AppColors.loss),
              _legend('Breakeven', breakeven, total, AppColors.neutral),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(String label, int count, int total, Color color) {
    return Row(
      children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text('$label ($count)', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
