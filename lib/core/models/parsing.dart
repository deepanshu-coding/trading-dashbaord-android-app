/// Delta returns big-decimal numeric fields (prices, sizes, pnl) as
/// *strings* to preserve precision, but small integer ids as raw numbers.
/// These helpers parse either shape defensively so a minor, undocumented
/// type change in the API response doesn't crash a screen.
library parsing;

double asDouble(dynamic v, [double fallback = 0]) {
  if (v == null) return fallback;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

int asInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt() ?? fallback;
  return fallback;
}

String asString(dynamic v, [String fallback = '']) => v?.toString() ?? fallback;

/// Delta timestamps on orders/fills are frequently microseconds-since-epoch
/// (as integers or numeric strings), while some payloads use ISO-8601
/// strings. This normalizes both to a local [DateTime].
DateTime asDateTime(dynamic v) {
  if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
  if (v is String) {
    final asNum = num.tryParse(v);
    if (asNum != null) return _fromEpochGuess(asNum);
    return DateTime.tryParse(v)?.toLocal() ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  if (v is num) return _fromEpochGuess(v);
  return DateTime.fromMillisecondsSinceEpoch(0);
}

DateTime _fromEpochGuess(num value) {
  // Heuristic on magnitude: seconds (~1e9-1e10), millis (~1e12-1e13),
  // or micros (~1e15-1e16).
  if (value > 1e15) {
    return DateTime.fromMicrosecondsSinceEpoch(value.toInt()).toLocal();
  } else if (value > 1e12) {
    return DateTime.fromMillisecondsSinceEpoch(value.toInt()).toLocal();
  } else {
    return DateTime.fromMillisecondsSinceEpoch((value * 1000).toInt()).toLocal();
  }
}
