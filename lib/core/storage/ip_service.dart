import 'package:dio/dio.dart';

/// Delta Exchange whitelists the **public** IP address the request appears
/// to originate from at their edge — not the phone's local/private LAN or
/// carrier-NAT address. So instead of reading the device's local IP (which
/// would be useless for whitelisting), this fetches the same public IPv4
/// and IPv6 the phone is currently using to reach the internet.
class IpService {
  final Dio _dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 8)));

  Future<String?> fetchPublicIPv4() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('https://api.ipify.org?format=json');
      return res.data?['ip'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<String?> fetchPublicIPv6() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('https://api64.ipify.org?format=json');
      final ip = res.data?['ip'] as String?;
      // api64 falls back to IPv4 when no IPv6 route exists; only surface it
      // as "IPv6" when it actually contains a colon.
      return (ip != null && ip.contains(':')) ? ip : null;
    } catch (_) {
      return null;
    }
  }
}
