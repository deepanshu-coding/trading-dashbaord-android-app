/// One calendar day's aggregated realized PnL, used for the daily PnL bar
/// chart and the "today" stat card.
class DailyPnl {
  final DateTime date; // local, truncated to midnight
  final double pnl;
  final int trades;

  const DailyPnl({required this.date, required this.pnl, required this.trades});
}

/// One ISO week's (Mon–Sun) aggregated realized PnL, used for the weekly
/// PnL bar chart and the "this week" stat card.
class WeeklyPnl {
  final DateTime weekStart; // local Monday, truncated to midnight
  final double pnl;
  final int trades;

  const WeeklyPnl({required this.weekStart, required this.pnl, required this.trades});
}
