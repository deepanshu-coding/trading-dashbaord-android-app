import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/analytics/dashboard_metrics.dart';
import '../core/analytics/fifo_pnl_engine.dart';
import '../core/models/closed_trade.dart';
import 'fills_provider.dart';
import 'positions_provider.dart';
import 'product_provider.dart';

class DashboardData {
  final DashboardMetrics metrics;
  final List<ClosedTrade> closedTrades; // chronological, oldest first

  const DashboardData({required this.metrics, required this.closedTrades});
}

/// The single computed source of truth for the Dashboard and Trade History
/// screens. Depends on three reads total (products, positions, fills) no
/// matter how many closed trades or how much history the user has —
/// everything else is arithmetic.
final dashboardDataProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  final catalog = await ref.watch(productCatalogProvider.future);
  final fills = await ref.watch(fillsProvider.future);
  final positions = await ref.watch(positionsProvider.future);

  final engine = FifoPnlEngine(catalog);
  engine.processFills(fills);

  final openUnrealized = positions.fold<double>(
    0,
    (sum, p) => sum + p.unrealizedPnl(catalog.contractValueOf(p.productId)),
  );

  final metrics = DashboardMetrics.compute(engine.closedTrades, openUnrealizedPnl: openUnrealized);

  final sortedTrades = [...engine.closedTrades]..sort((a, b) => a.exitTime.compareTo(b.exitTime));
  return DashboardData(metrics: metrics, closedTrades: sortedTrades);
});
