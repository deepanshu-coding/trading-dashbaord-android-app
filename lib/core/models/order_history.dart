import 'parsing.dart';

/// Maps `GET /v2/orders/history` result entries (cancelled and closed
/// orders). Used for the "order-level" view in Trade Logs, alongside raw
/// fills, so the user can see intent (order state, unfilled size) as well
/// as execution.
class OrderHistoryEntry {
  final int id;
  final int productId;
  final String productSymbol;
  final String side;
  final String orderType;
  final String state; // closed | cancelled
  final double size;
  final double unfilledSize;
  final double averageFillPrice;
  final double limitPrice;
  final double paidCommission;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderHistoryEntry({
    required this.id,
    required this.productId,
    required this.productSymbol,
    required this.side,
    required this.orderType,
    required this.state,
    required this.size,
    required this.unfilledSize,
    required this.averageFillPrice,
    required this.limitPrice,
    required this.paidCommission,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderHistoryEntry.fromJson(Map<String, dynamic> j) => OrderHistoryEntry(
        id: asInt(j['id']),
        productId: asInt(j['product_id']),
        productSymbol: asString(j['product_symbol'] ?? j['product']?['symbol'], '—'),
        side: asString(j['side'], 'buy').toLowerCase(),
        orderType: asString(j['order_type'], 'limit_order'),
        state: asString(j['state'], 'closed').toLowerCase(),
        size: asDouble(j['size']),
        unfilledSize: asDouble(j['unfilled_size']),
        averageFillPrice: asDouble(j['average_fill_price']),
        limitPrice: asDouble(j['limit_price']),
        paidCommission: asDouble(j['paid_commission']),
        createdAt: asDateTime(j['created_at']),
        updatedAt: asDateTime(j['updated_at']),
      );

  double get filledSize => size - unfilledSize;
}
