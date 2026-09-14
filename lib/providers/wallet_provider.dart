import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/wallet_balance.dart';
import 'session_provider.dart';

/// `GET /v2/wallet/balances` — one authenticated call, weight 3.
final walletBalancesProvider = FutureProvider.autoDispose<List<WalletBalance>>((ref) async {
  final client = ref.read(apiClientProvider);
  final res = await client.getAuthed('/v2/wallet/balances') as Map<String, dynamic>;
  final result = (res['result'] as List?) ?? const [];
  return result.map((e) => WalletBalance.fromJson(e as Map<String, dynamic>)).toList();
});
