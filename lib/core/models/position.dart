import 'parsing.dart';

/// Maps `GET /v2/positions/margined` result entries. `size` is signed on
/// Delta (positive = long, negative = short) rather than carrying a
/// separate `side` field.
class Position {
  final int productId;
  final String productSymbol;
  final double size;
  final double entryPrice;
  final double markPrice;
  final double liquidationPrice;
  final double margin;
  final double realizedPnl;
  final double realizedFunding;

  const Position({
    required this.productId,
    required this.productSymbol,
    required this.size,
    required this.entryPrice,
    required this.markPrice,
    required this.liquidationPrice,
    required this.margin,
    required this.realizedPnl,
    required this.realizedFunding,
  });

  factory Position.fromJson(Map<String, dynamic> j) => Position(
        productId: asInt(j['product_id']),
        productSymbol: asString(j['product_symbol'] ?? j['product']?['symbol'], '—'),
        size: asDouble(j['size']),
        entryPrice: asDouble(j['entry_price']),
        markPrice: asDouble(j['mark_price']),
        liquidationPrice: asDouble(j['liquidation_price']),
        margin: asDouble(j['margin']),
        realizedPnl: asDouble(j['realized_pnl']),
        realizedFunding: asDouble(j['realized_funding']),
      );

  bool get isLong => size > 0;
  bool get isShort => size < 0;

  /// Unrealized PnL isn't always returned directly on this endpoint, so it
  /// is derived from mark vs entry — correct for vanilla (non-inverse)
  /// contracts. [contractValue] (from the product catalog) converts
  /// contract count to underlying-asset-equivalent size.
  double unrealizedPnl(double contractValue) => (markPrice - entryPrice) * size * contractValue;
}
