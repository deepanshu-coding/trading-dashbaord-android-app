import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/fill.dart';
import 'session_provider.dart';

/// `GET /v2/fills` — weight 10 per call, so pagination is capped at
/// [_maxPages] pages of [_pageSize] each (default: up to 2,000 most recent
/// fills). That is the single most expensive read in the app and is also
/// the *only* data source the entire trade-history / analytics dashboard
/// is computed from — everything else (win rate, PnL curves, holding
/// times) is derived client-side rather than fetched.
final fillsProvider = FutureProvider.autoDispose<List<Fill>>((ref) async {
  final client = ref.read(apiClientProvider);
  const pageSize = 200;
  const maxPages = 10;

  final fills = <Fill>[];
  String? after;
  var page = 0;

  do {
    final query = <String, String>{
      'page_size': '$pageSize',
      if (after != null) 'after': after,
    };
    final res = await client.getAuthed('/v2/fills', query: query) as Map<String, dynamic>;
    final result = (res['result'] as List?) ?? const [];
    fills.addAll(result.map((e) => Fill.fromJson(e as Map<String, dynamic>)));
    final meta = res['meta'] as Map<String, dynamic>?;
    after = meta?['after'] as String?;
    page++;
  } while (after != null && after.isNotEmpty && page < maxPages);

  return fills;
});
