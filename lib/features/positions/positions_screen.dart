import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/position.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/positions_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../onboarding/api_setup_screen.dart';

class PositionsScreen extends ConsumerWidget {
  const PositionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final positionsAsync = ref.watch(positionsProvider);
    final catalogAsync = ref.watch(productCatalogProvider);

    return RefreshIndicator(
      color: AppColors.brandBlueLight,
      onRefresh: () async => ref.invalidate(positionsProvider),
      child: positionsAsync.when(
        loading: () => const LoadingView(message: 'Fetching open positions…'),
        error: (err, _) => ListView(children: [
          SizedBox(
            height: 480,
            child: ErrorView(
              error: err,
              onRetry: () => ref.invalidate(positionsProvider),
              onOpenSettings: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ApiSetupScreen()),
              ),
            ),
          ),
        ]),
        data: (positions) {
          if (positions.isEmpty) {
            return ListView(children: const [
              SizedBox(
                height: 420,
                child: Center(
                  child: Text('No open positions right now.', style: TextStyle(color: AppColors.textMuted)),
                ),
              ),
            ]);
          }
          final catalog = catalogAsync.asData?.value;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            itemCount: positions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = positions[i];
              final contractValue = catalog?.contractValueOf(p.productId) ?? 1;
              return _PositionCard(position: p, contractValue: contractValue);
            },
          );
        },
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  final Position position;
  final double contractValue;

  const _PositionCard({required this.position, required this.contractValue});

  @override
  Widget build(BuildContext context) {
    final upnl = position.unrealizedPnl(contractValue);
    final color = AppColors.pnlColor(upnl);
    final sideColor = position.isLong ? AppColors.profit : AppColors.loss;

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: sideColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                child: Text(
                  position.isLong ? 'LONG' : 'SHORT',
                  style: AppTheme.sans(size: 11, weight: FontWeight.w800, color: sideColor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(position.productSymbol, style: AppTheme.sans(size: 15, weight: FontWeight.w700)),
              ),
              Text(
                Formatters.moneySigned(upnl),
                style: AppTheme.sans(size: 16, weight: FontWeight.w800, color: color),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _field('Size', Formatters.number(position.size.abs())),
              _field('Entry', Formatters.money(position.entryPrice)),
              _field('Mark', Formatters.money(position.markPrice)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _field('Liq. Price', position.liquidationPrice > 0 ? Formatters.money(position.liquidationPrice) : '—'),
              _field('Margin', Formatters.money(position.margin)),
              _field('Realized', Formatters.moneySigned(position.realizedPnl)),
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
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 3),
          Text(value, style: AppTheme.sans(size: 13, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}
