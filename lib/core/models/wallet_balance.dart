import 'parsing.dart';

/// Maps `GET /v2/wallet/balances` result entries.
/// Field names verified against Delta's documented Wallet schema and the
/// python-rest-client reference; if a live response differs, only this
/// class needs to change — no other screen touches raw JSON.
class WalletBalance {
  final int assetId;
  final String assetSymbol;
  final double balance;
  final double availableBalance;
  final double orderMargin;
  final double positionMargin;
  final double unrealizedPnl;

  const WalletBalance({
    required this.assetId,
    required this.assetSymbol,
    required this.balance,
    required this.availableBalance,
    required this.orderMargin,
    required this.positionMargin,
    required this.unrealizedPnl,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> j) => WalletBalance(
        assetId: asInt(j['asset_id']),
        assetSymbol: asString(j['asset_symbol'] ?? j['asset']?['symbol'], '—'),
        balance: asDouble(j['balance']),
        availableBalance: asDouble(j['available_balance'] ?? j['available_balance_for_robo']),
        orderMargin: asDouble(j['order_margin']),
        positionMargin: asDouble(j['position_margin']),
        unrealizedPnl: asDouble(j['unrealized_pnl']),
      );

  double get equity => balance + unrealizedPnl;
}
