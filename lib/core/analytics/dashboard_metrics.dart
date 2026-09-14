import '../models/closed_trade.dart';
import 'pnl_bucket.dart';

/// Every number the dashboard shows — total PnL, per-day/per-week PnL, win
/// rate, average win/loss, average holding time, equity curve — is derived
/// once, here, from the closed-trade list that [FifoPnlEngine] produces.
/// Screens just read fields off this object; none of them touch raw fills.
class DashboardMetrics {
  final double totalRealizedPnl;
  final double openUnrealizedPnl;
  final double todayPnl;
  final double thisWeekPnl;
  final int totalTrades;
  final int winCount;
  final int lossCount;
  final int breakevenCount;
  final double winRate; // 0..100
  final double avgWin; // mean net PnL of winning trades
  final double avgLoss; // mean net PnL of losing trades (negative)
  final double avgTradePnl;
  final Duration avgHoldingTime;
  final Duration avgHoldingTimeWins;
  final Duration avgHoldingTimeLosses;
  final double profitFactor; // gross profit / gross loss (abs)
  final double bestTrade;
  final double worstTrade;
  final double totalCommission;
  final List<DailyPnl> dailyPnl; // ascending by date
  final List<WeeklyPnl> weeklyPnl; // ascending by week
  final List<double> equityCurve; // cumulative realized PnL, trade-by-trade

  const DashboardMetrics({
    required this.totalRealizedPnl,
    required this.openUnrealizedPnl,
    required this.todayPnl,
    required this.thisWeekPnl,
    required this.totalTrades,
    required this.winCount,
    required this.lossCount,
    required this.breakevenCount,
    required this.winRate,
    required this.avgWin,
    required this.avgLoss,
    required this.avgTradePnl,
    required this.avgHoldingTime,
    required this.avgHoldingTimeWins,
    required this.avgHoldingTimeLosses,
    required this.profitFactor,
    required this.bestTrade,
    required this.worstTrade,
    required this.totalCommission,
    required this.dailyPnl,
    required this.weeklyPnl,
    required this.equityCurve,
  });

  double get totalPnl => totalRealizedPnl + openUnrealizedPnl;

  factory DashboardMetrics.empty({double openUnrealizedPnl = 0}) => DashboardMetrics(
        totalRealizedPnl: 0,
        openUnrealizedPnl: openUnrealizedPnl,
        todayPnl: 0,
        thisWeekPnl: 0,
        totalTrades: 0,
        winCount: 0,
        lossCount: 0,
        breakevenCount: 0,
        winRate: 0,
        avgWin: 0,
        avgLoss: 0,
        avgTradePnl: 0,
        avgHoldingTime: Duration.zero,
        avgHoldingTimeWins: Duration.zero,
        avgHoldingTimeLosses: Duration.zero,
        profitFactor: 0,
        bestTrade: 0,
        worstTrade: 0,
        totalCommission: 0,
        dailyPnl: const [],
        weeklyPnl: const [],
        equityCurve: const [],
      );

  static DateTime _mondayOf(DateTime d) {
    final dayOnly = DateTime(d.year, d.month, d.day);
    return dayOnly.subtract(Duration(days: dayOnly.weekday - 1));
  }

  factory DashboardMetrics.compute(List<ClosedTrade> trades, {double openUnrealizedPnl = 0}) {
    if (trades.isEmpty) return DashboardMetrics.empty(openUnrealizedPnl: openUnrealizedPnl);

    final sorted = [...trades]..sort((a, b) => a.exitTime.compareTo(b.exitTime));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = _mondayOf(now);

    double totalPnl = 0;
    double todayPnl = 0;
    double thisWeekPnl = 0;
    double grossProfit = 0;
    double grossLoss = 0; // stored positive
    double totalCommission = 0;
    int wins = 0, losses = 0, breakeven = 0;
    Duration totalHold = Duration.zero;
    Duration winHold = Duration.zero;
    Duration lossHold = Duration.zero;
    double best = sorted.first.netPnl;
    double worst = sorted.first.netPnl;

    final byDay = <DateTime, List<double>>{};
    final byWeek = <DateTime, List<double>>{};
    final equityCurve = <double>[];
    double running = 0;

    for (final t in sorted) {
      final pnl = t.netPnl;
      totalPnl += pnl;
      totalCommission += t.commission;
      running += pnl;
      equityCurve.add(running);

      if (pnl > 0) {
        wins++;
        grossProfit += pnl;
        winHold += t.holdingTime;
      } else if (pnl < 0) {
        losses++;
        grossLoss += pnl.abs();
        lossHold += t.holdingTime;
      } else {
        breakeven++;
      }
      totalHold += t.holdingTime;
      if (pnl > best) best = pnl;
      if (pnl < worst) worst = pnl;

      final dayKey = DateTime(t.exitTime.year, t.exitTime.month, t.exitTime.day);
      byDay.putIfAbsent(dayKey, () => []).add(pnl);
      final weekKey = _mondayOf(t.exitTime);
      byWeek.putIfAbsent(weekKey, () => []).add(pnl);

      if (dayKey == today) todayPnl += pnl;
      if (!weekKey.isBefore(weekStart)) thisWeekPnl += pnl;
    }

    final dailyList = byDay.entries.map((e) => DailyPnl(date: e.key, pnl: e.value.fold(0.0, (a, b) => a + b), trades: e.value.length)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final weeklyList = byWeek.entries.map((e) => WeeklyPnl(weekStart: e.key, pnl: e.value.fold(0.0, (a, b) => a + b), trades: e.value.length)).toList()
      ..sort((a, b) => a.weekStart.compareTo(b.weekStart));

    final n = sorted.length;
    return DashboardMetrics(
      totalRealizedPnl: totalPnl,
      openUnrealizedPnl: openUnrealizedPnl,
      todayPnl: todayPnl,
      thisWeekPnl: thisWeekPnl,
      totalTrades: n,
      winCount: wins,
      lossCount: losses,
      breakevenCount: breakeven,
      winRate: n == 0 ? 0 : (wins / n) * 100,
      avgWin: wins == 0 ? 0 : grossProfit / wins,
      avgLoss: losses == 0 ? 0 : -(grossLoss / losses),
      avgTradePnl: n == 0 ? 0 : totalPnl / n,
      avgHoldingTime: n == 0 ? Duration.zero : totalHold ~/ n,
      avgHoldingTimeWins: wins == 0 ? Duration.zero : winHold ~/ wins,
      avgHoldingTimeLosses: losses == 0 ? Duration.zero : lossHold ~/ losses,
      profitFactor: grossLoss == 0 ? (grossProfit > 0 ? double.infinity : 0) : grossProfit / grossLoss,
      bestTrade: best,
      worstTrade: worst,
      totalCommission: totalCommission,
      dailyPnl: dailyList,
      weeklyPnl: weeklyList,
      equityCurve: equityCurve,
    );
  }
}
