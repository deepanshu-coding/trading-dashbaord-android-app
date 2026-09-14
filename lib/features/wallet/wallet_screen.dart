import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/wallet_balance.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../onboarding/api_setup_screen.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(walletBalancesProvider);

    return RefreshIndicator(
      color: AppColors.brandBlueLight,
      onRefresh: () async => ref.invalidate(walletBalancesProvider),
      child: walletAsync.when(
        loading: () => const LoadingView(message: 'Fetching wallet balances…'),
        error: (err, _) => ListView(children: [
          SizedBox(
            height: 480,
            child: ErrorView(
              error: err,
              onRetry: () => ref.invalidate(walletBalancesProvider),
              onOpenSettings: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ApiSetupScreen()),
              ),
            ),
          ),
        ]),
        data: (balances) {
          final nonZero = balances
              .where((b) => b.balance != 0 || b.positionMargin != 0 || b.orderMargin != 0)
              .toList();
          if (nonZero.isEmpty) {
            return ListView(children: const [
              SizedBox(
                height: 420,
                child: Center(
                  child: Text('No balances found.', style: TextStyle(color: AppColors.textMuted)),
                ),
              ),
            ]);
          }
          final totalEquity = nonZero.fold<double>(0, (s, b) => s + b.equity);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            children: [
              Container(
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
                      'TOTAL EQUITY',
                      style: AppTheme.sans(
                        size: 11.5,
                        weight: FontWeight.w700,
                        color: Colors.white70,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Formatters.money(totalEquity),
                      style: AppTheme.serif(size: 30, weight: FontWeight.w800, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('Assets', style: AppTheme.serif(size: 16, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              for (final b in nonZero) ...[
                _BalanceCard(balance: b),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final WalletBalance balance;

  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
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
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.brandBlue.withOpacity(0.2),
                child: Text(
                  balance.assetSymbol.isNotEmpty ? balance.assetSymbol[0] : '?',
                  style: AppTheme.serif(size: 14, weight: FontWeight.w800, color: AppColors.brandBlueLight),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  balance.assetSymbol,
                  style: AppTheme.sans(size: 15, weight: FontWeight.w700),
                ),
              ),
              Text(
                Formatters.money(balance.balance),
                style: AppTheme.sans(size: 15, weight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _field('Available', Formatters.money(balance.availableBalance)),
              _field('Order Margin', Formatters.money(balance.orderMargin)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _field('Position Margin', Formatters.money(balance.positionMargin)),
              _field(
                'Unrealized',
                Formatters.moneySigned(balance.unrealizedPnl),
                color: AppColors.pnlColor(balance.unrealizedPnl),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(String label, String value, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTheme.sans(
              size: 13,
              weight: FontWeight.w600,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
