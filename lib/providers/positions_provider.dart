import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/position.dart';
import 'session_provider.dart';

/// `GET /v2/positions/margined` — one authenticated call, weight 3. Returns
/// every product with a non-zero margin allocation; screens filter to
/// `size != 0` for the "open positions" view.
final positionsProvider = FutureProvider.autoDispose<List<Position>>((ref) async {
  final client = ref.read(apiClientProvider);
  final res = await client.getAuthed('/v2/positions/margined') as Map<String, dynamic>;
  final result = res['result'];
  final list = result is List ? result : (result == null ? const [] : [result]);
  return list
      .map((e) => Position.fromJson(e as Map<String, dynamic>))
      .where((p) => p.size != 0)
      .toList();
});
