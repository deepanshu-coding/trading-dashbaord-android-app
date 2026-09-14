import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _money = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  static final _moneyCompact = NumberFormat.compactCurrency(symbol: '\$', decimalDigits: 1);
  static final _plain = NumberFormat('#,##0.####');
  static final _pct = NumberFormat('##0.0');
  static final _dateShort = DateFormat('dd MMM');
  static final _dateTime = DateFormat('dd MMM, hh:mm a');

  static String money(num v) => _money.format(v);
  static String moneySigned(num v) => '${v >= 0 ? '+' : ''}${_money.format(v)}';
  static String moneyCompact(num v) => _moneyCompact.format(v);
  static String number(num v) => _plain.format(v);
  static String percent(num v) => '${_pct.format(v)}%';
  static String dateShort(DateTime d) => _dateShort.format(d);
  static String dateTime(DateTime d) => _dateTime.format(d);

  static String duration(Duration d) {
    if (d.inDays > 0) return '${d.inDays}d ${d.inHours % 24}h';
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes % 60}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds % 60}s';
    return '${d.inSeconds}s';
  }
}
