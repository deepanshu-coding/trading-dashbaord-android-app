/// A matched, closed round-trip (or partial close) produced by
/// [FifoPnlEngine] from a raw fill stream. This is the unit the whole
/// analytics dashboard is built on: one entry per realized-PnL event.
class ClosedTrade {
  final int productId;
  final String productSymbol;
  final bool wasLong; // true = closed a long (i.e. entry was a buy)
  final double size; // contracts closed in this match
  final double entryPrice;
  final double exitPrice;
  final DateTime entryTime;
  final DateTime exitTime;
  final double grossPnl; // in settling-asset terms, before commission
  final double commission; // commission attributed to the closing fill,
  // pro-rated by size

  const ClosedTrade({
    required this.productId,
    required this.productSymbol,
    required this.wasLong,
    required this.size,
    required this.entryPrice,
    required this.exitPrice,
    required this.entryTime,
    required this.exitTime,
    required this.grossPnl,
    required this.commission,
  });

  double get netPnl => grossPnl - commission;
  bool get isWin => netPnl > 0;
  bool get isLoss => netPnl < 0;
  Duration get holdingTime => exitTime.difference(entryTime);
}
