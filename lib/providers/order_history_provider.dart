import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/order_history.dart';
import 'session_provider.dart';

/// `GET /v2/orders/history` — weight 10 per call. Capped to a handful of
/// pages; this powers the order-level (as opposed to fill-level) view in
/// Trade Logs.
final orderHistoryProvider = FutureProvider.autoDispose<List<OrderHistoryEntry>>((ref) async {
  final client = ref.read(apiClientProvider);
  const pageSize = 100;
  const maxPages = 5;

  final orders = <OrderHistoryEntry>[];
  String? after;
  var page = 0;

  do {
    final query = <String, String>{
      'page_size': '$pageSize',
      if (after != null) 'after': after,
    };
    final res = await client.getAuthed('/v2/orders/history', query: query) as Map<String, dynamic>;
    final result = (res['result'] as List?) ?? const [];
    orders.addAll(result.map((e) => OrderHistoryEntry.fromJson(e as Map<String, dynamic>)));
    final meta = res['meta'] as Map<String, dynamic>?;
    after = meta?['after'] as String?;
    page++;
  } while (after != null && after.isNotEmpty && page < maxPages);

  return orders;
});
