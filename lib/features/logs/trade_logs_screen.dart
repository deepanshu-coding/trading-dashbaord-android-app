import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/fill.dart';
import '../../core/models/order_history.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/fills_provider.dart';
import '../../providers/order_history_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../onboarding/api_setup_screen.dart';

class TradeLogsScreen extends StatelessWidget {
  const TradeLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(12)),
            child: TabBar(
              indicator: BoxDecoration(color: AppColors.brandBlue, borderRadius: BorderRadius.circular(12)),
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: AppTheme.sans(size: 13, weight: FontWeight.w700),
              dividerColor: Colors.transparent,
              tabs: const [Tab(text: 'Fills'), Tab(text: 'Orders')],
            ),
          ),
          const Expanded(
            child: TabBarView(children: [_FillsTab(), _OrdersTab()]),
          ),
        ],
      ),
    );
  }
}

class _FillsTab extends ConsumerWidget {
  const _FillsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fillsAsync = ref.watch(fillsProvider);
    return RefreshIndicator(
      color: AppColors.brandBlueLight,
      onRefresh: () async => ref.invalidate(fillsProvider),
      child: fillsAsync.when(
        loading: () => const LoadingView(message: 'Fetching fills…'),
        error: (err, _) => ListView(children: [
          SizedBox(
            height: 420,
            child: ErrorView(
              error: err,
              onRetry: () => ref.invalidate(fillsProvider),
              onOpenSettings: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ApiSetupScreen()),
              ),
            ),
          ),
        ]),
        data: (fills) {
          if (fills.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 420, child: Center(child: Text('No fills found.', style: TextStyle(color: AppColors.textMuted)))),
            ]);
          }
          final sorted = [...fills]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _FillTile(fill: sorted[i]),
          );
        },
      ),
    );
  }
}

class _FillTile extends StatelessWidget {
  final Fill fill;

  const _FillTile({required this.fill});

  @override
  Widget build(BuildContext context) {
    final isBuy = fill.side == 'buy';
    final sideColor = isBuy ? AppColors.profit : AppColors.loss;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 34,
            decoration: BoxDecoration(color: sideColor, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(fill.productSymbol, style: AppTheme.sans(size: 14, weight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    Text(isBuy ? 'BUY' : 'SELL', style: AppTheme.sans(size: 11, weight: FontWeight.w800, color: sideColor)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(Formatters.dateTime(fill.createdAt), style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${Formatters.number(fill.size)} @ ${Formatters.money(fill.price)}',
                  style: AppTheme.sans(size: 13, weight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('fee ${Formatters.money(fill.commission)} · ${fill.role}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrdersTab extends ConsumerWidget {
  const _OrdersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderHistoryProvider);
    return RefreshIndicator(
      color: AppColors.brandBlueLight,
      onRefresh: () async => ref.invalidate(orderHistoryProvider),
      child: ordersAsync.when(
        loading: () => const LoadingView(message: 'Fetching order history…'),
        error: (err, _) => ListView(children: [
          SizedBox(
            height: 420,
            child: ErrorView(
              error: err,
              onRetry: () => ref.invalidate(orderHistoryProvider),
              onOpenSettings: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ApiSetupScreen()),
              ),
            ),
          ),
        ]),
        data: (orders) {
          if (orders.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 420, child: Center(child: Text('No order history found.', style: TextStyle(color: AppColors.textMuted)))),
            ]);
          }
          final sorted = [...orders]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _OrderTile(order: sorted[i]),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderHistoryEntry order;

  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == 'buy';
    final sideColor = isBuy ? AppColors.profit : AppColors.loss;
    final isCancelled = order.state == 'cancelled';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(order.productSymbol, style: AppTheme.sans(size: 14, weight: FontWeight.w700)),
              const SizedBox(width: 6),
              Text(isBuy ? 'BUY' : 'SELL', style: AppTheme.sans(size: 11, weight: FontWeight.w800, color: sideColor)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (isCancelled ? AppColors.warning : AppColors.neutral).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.state.toUpperCase(),
                  style: AppTheme.sans(size: 10, weight: FontWeight.w800, color: isCancelled ? AppColors.warning : AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(Formatters.dateTime(order.updatedAt), style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              _field('Filled', '${Formatters.number(order.filledSize)}/${Formatters.number(order.size)}'),
              _field('Avg Price', Formatters.money(order.averageFillPrice)),
              _field('Fee', Formatters.money(order.paidCommission)),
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
