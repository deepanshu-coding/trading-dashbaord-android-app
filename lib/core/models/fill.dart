import 'parsing.dart';

/// Maps `GET /v2/fills` result entries — one row per individual execution
/// (a single order can generate multiple fills). This is the raw "trade
/// log"; the FIFO engine (see core/analytics) turns a sequence of these
/// into matched, closed round-trip trades for the History screen.
class Fill {
  final int id;
  final int productId;
  final String productSymbol;
  final String side; // buy | sell
  final double size;
  final double price;
  final double commission;
  final String role; // maker | taker
  final String orderType;
  final int orderId;
  final DateTime createdAt;

  const Fill({
    required this.id,
    required this.productId,
    required this.productSymbol,
    required this.side,
    required this.size,
    required this.price,
    required this.commission,
    required this.role,
    required this.orderType,
    required this.orderId,
    required this.createdAt,
  });

  factory Fill.fromJson(Map<String, dynamic> j) => Fill(
        id: asInt(j['id']),
        productId: asInt(j['product_id']),
        productSymbol: asString(j['product_symbol'] ?? j['product']?['symbol'], '—'),
        side: asString(j['side'], 'buy').toLowerCase(),
        size: asDouble(j['size']),
        price: asDouble(j['price']),
        commission: asDouble(j['commission']),
        role: asString(j['role'], 'taker').toLowerCase(),
        orderType: asString(j['order_type'] ?? j['fill_type'], 'limit_order'),
        orderId: asInt(j['order_id']),
        createdAt: asDateTime(j['created_at']),
      );

  /// +size for a buy fill, -size for a sell fill — matches Delta's signed
  /// position-size convention so fills can be summed directly.
  double get signedSize => side == 'buy' ? size : -size;
}
