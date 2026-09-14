import 'dart:collection';

import '../models/closed_trade.dart';
import '../models/fill.dart';
import '../models/product.dart';

class _Lot {
  double size; // remaining open size, always > 0
  final double price;
  final DateTime time;
  final double commissionPerUnit;

  _Lot({required this.size, required this.price, required this.time, required this.commissionPerUnit});
}

/// Turns a raw fill stream (from `GET /v2/fills`) into a list of matched,
/// realized [ClosedTrade]s using FIFO (first-in-first-out) lot matching —
/// the same convention Delta and most exchanges use for realized PnL.
///
/// Why this exists: the fills endpoint only reports *executions*, not
/// matched round trips, and it costs 10 rate-limit units per call (vs. 3
/// for balances/positions) — so rather than calling a second, heavier
/// endpoint per trade, the whole "trade history" and every PnL statistic
/// on the dashboard is derived client-side from a single `/v2/fills` pull
/// plus the (cached, public) `/v2/products` catalog for contract values.
///
/// Handles partial closes and direction flips (e.g. a sell fill that closes
/// an existing long and opens a new short in the same execution).
class FifoPnlEngine {
  final ProductCatalog catalog;
  final Map<int, Queue<_Lot>> _longLots = {};
  final Map<int, Queue<_Lot>> _shortLots = {};
  final Map<int, String> _symbolOf = {};
  final List<ClosedTrade> closedTrades = [];

  FifoPnlEngine(this.catalog);

  /// Feeds a batch of fills through the matcher. Fills are sorted
  /// chronologically internally, so callers can pass pages in any order.
  void processFills(Iterable<Fill> fills) {
    final sorted = fills.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final f in sorted) {
      _processFill(f);
    }
  }

  void _processFill(Fill f) {
    _symbolOf[f.productId] = f.productSymbol;
    final contractValue = catalog.contractValueOf(f.productId);
    final isBuy = f.side == 'buy';
    final commissionPerUnit = f.size > 0 ? f.commission / f.size : 0.0;

    final closingQueue = isBuy
        ? _shortLots.putIfAbsent(f.productId, () => Queue<_Lot>())
        : _longLots.putIfAbsent(f.productId, () => Queue<_Lot>());
    final openingQueue = isBuy
        ? _longLots.putIfAbsent(f.productId, () => Queue<_Lot>())
        : _shortLots.putIfAbsent(f.productId, () => Queue<_Lot>());

    var remaining = f.size;

    while (remaining > 1e-12 && closingQueue.isNotEmpty) {
      final lot = closingQueue.first;
      final matched = remaining < lot.size ? remaining : lot.size;

      // Closing a short (isBuy): profit when price fell -> (entry - exit).
      // Closing a long (!isBuy): profit when price rose -> (exit - entry).
      final grossPnl = isBuy
          ? (lot.price - f.price) * matched * contractValue
          : (f.price - lot.price) * matched * contractValue;
      final commission = matched * (lot.commissionPerUnit + commissionPerUnit);

      closedTrades.add(ClosedTrade(
        productId: f.productId,
        productSymbol: f.productSymbol.isNotEmpty ? f.productSymbol : (_symbolOf[f.productId] ?? '—'),
        wasLong: !isBuy, // a buy fill closes a short lot; a sell closes a long lot
        size: matched,
        entryPrice: lot.price,
        exitPrice: f.price,
        entryTime: lot.time,
        exitTime: f.createdAt,
        grossPnl: grossPnl,
        commission: commission,
      ));

      lot.size -= matched;
      remaining -= matched;
      if (lot.size <= 1e-9) closingQueue.removeFirst();
    }

    if (remaining > 1e-9) {
      openingQueue.add(_Lot(
        size: remaining,
        price: f.price,
        time: f.createdAt,
        commissionPerUnit: commissionPerUnit,
      ));
    }
  }

  /// Net signed open size per product still resting after all processed
  /// fills — useful as a sanity cross-check against the live `/positions`
  /// endpoint (the two should reconcile, modulo fills outside the fetched
  /// history window).
  Map<int, double> get openSizeByProduct {
    final out = <int, double>{};
    for (final e in _longLots.entries) {
      out[e.key] = (out[e.key] ?? 0) + e.value.fold(0.0, (s, l) => s + l.size);
    }
    for (final e in _shortLots.entries) {
      out[e.key] = (out[e.key] ?? 0) - e.value.fold(0.0, (s, l) => s + l.size);
    }
    return out;
  }
}
