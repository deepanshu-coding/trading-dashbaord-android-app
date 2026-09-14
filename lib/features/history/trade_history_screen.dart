import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/closed_trade.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../onboarding/api_setup_screen.dart';

class TradeHistoryScreen extends ConsumerWidget {
  const TradeHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(dashboardDataProvider);

    return RefreshIndicator(
      color: AppColors.brandBlueLight,
      onRefresh: () async => ref.invalidate(dashboardDataProvider),
      child: dataAsync.when(
        loading: () => const LoadingView(message: 'Matching trades from fills…'),
        error: (err, _) => ListView(children: [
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
        ]),
        data: (data) {
          if (data.closedTrades.isEmpty) {
            return ListView(children: const [
              SizedBox(
                height: 420,
                child: Center(child: Text('No closed trades in the fetched history yet.', style: TextStyle(color: AppColors.textMuted))),
              ),
            ]);
          }
          final sorted = [...data.closedTrades]..sort((a, b) => b.exitTime.compareTo(a.exitTime));
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _ClosedTradeTile(trade: sorted[i]),
          );
        },
      ),
    );
  }
}

class _ClosedTradeTile extends StatelessWidget {
  final ClosedTrade trade;

  const _ClosedTradeTile({required this.trade});

  @override
  Widget build(BuildContext context) {
    final pnlColor = AppColors.pnlColor(trade.netPnl);
    final sideColor = trade.wasLong ? AppColors.profit : AppColors.loss;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: sideColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                child: Text(trade.wasLong ? 'LONG' : 'SHORT',
                    style: AppTheme.sans(size: 10.5, weight: FontWeight.w800, color: sideColor)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(trade.productSymbol, style: AppTheme.sans(size: 14, weight: FontWeight.w700))),
              Text(Formatters.moneySigned(trade.netPnl), style: AppTheme.sans(size: 15, weight: FontWeight.w800, color: pnlColor)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _field('Entry', Formatters.money(trade.entryPrice)),
              _field('Exit', Formatters.money(trade.exitPrice)),
              _field('Size', Formatters.number(trade.size)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _field('Held', Formatters.duration(trade.holdingTime)),
              _field('Fee', Formatters.money(trade.commission)),
              _field('Exited', Formatters.dateShort(trade.exitTime)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
          const SizedBox(height: 2),
          Text(value, style: AppTheme.sans(size: 12.5, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}
