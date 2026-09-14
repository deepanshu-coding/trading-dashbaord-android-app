import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Thin, read-only REST client for the Delta Exchange India **production**
/// API (`https://api.india.delta.exchange`).
///
/// Auth scheme (per https://docs.delta.exchange/#authentication):
///   signature = hex(HMAC_SHA256(secret, method + timestamp + requestPath + queryString + body))
///   headers: api-key, signature, timestamp (unix seconds), User-Agent, Content-Type
///
/// This app only ever issues GET requests (wallet, positions, orders,
/// fills, products, tickers) — it never places, edits or cancels orders.
class DeltaApiClient {
  static const String baseUrl = 'https://api.india.delta.exchange';

  final Dio _dio;
  String? apiKey;
  String? apiSecret;

  DeltaApiClient({this.apiKey, this.apiSecret})
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 20),
            headers: {
              'Accept': 'application/json',
              'User-Agent': 'enalisis-monitor-flutter/1.0',
            },
          ),
        );

  void updateCredentials({required String apiKey, required String apiSecret}) {
    this.apiKey = apiKey;
    this.apiSecret = apiSecret;
  }

  bool get hasCredentials => (apiKey?.isNotEmpty ?? false) && (apiSecret?.isNotEmpty ?? false);

  String _timestamp() => (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();

  String _sign(String message, String secret) {
    final hmac = Hmac(sha256, utf8.encode(secret));
    return hmac.convert(utf8.encode(message)).toString();
  }

  /// Builds the exact query-string used both for signing and for the wire
  /// request, so the two can never drift out of sync. Empty values are
  /// dropped; order of insertion is preserved.
  String _buildQueryString(Map<String, String>? query) {
    if (query == null || query.isEmpty) return '';
    final entries = query.entries.where((e) => e.value.isNotEmpty);
    if (entries.isEmpty) return '';
    return '?${entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&')}';
  }

  /// Performs an authenticated GET request against [path] (e.g. `/v2/fills`).
  Future<dynamic> getAuthed(String path, {Map<String, String>? query}) {
    return _request('GET', path, query: query, authed: true);
  }

  /// Performs an unauthenticated (public) GET request, e.g. `/v2/products`.
  Future<dynamic> getPublic(String path, {Map<String, String>? query}) {
    return _request('GET', path, query: query, authed: false);
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    required bool authed,
  }) async {
    final queryString = _buildQueryString(query);
    final headers = <String, dynamic>{};

    if (authed) {
      if (!hasCredentials) {
        throw DeltaApiException('credentials_missing', 'API key/secret not configured yet.');
      }
      final timestamp = _timestamp();
      final payload = '$method$timestamp$path$queryString';
      final signature = _sign(payload, apiSecret!);
      headers['api-key'] = apiKey;
      headers['timestamp'] = timestamp;
      headers['signature'] = signature;
    }

    try {
      final response = await _dio.request(
        '$path$queryString',
        options: Options(method: method, headers: headers),
      );
      return _unwrap(response.data);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return _unwrap(data); // throws DeltaApiException with server detail
      }
      throw DeltaApiException(
        'network_error',
        e.message ?? 'Network request failed. Check your connection.',
      );
    }
  }

  /// Unwraps Delta's `{ success, result, meta }` / `{ success:false, error }`
  /// envelope, throwing [DeltaApiException] on failure.
  dynamic _unwrap(dynamic data) {
    if (data is! Map<String, dynamic>) return data;
    final success = data['success'] == true;
    if (success) {
      return {'result': data['result'], 'meta': data['meta']};
    }
    final error = data['error'];
    if (error is Map<String, dynamic>) {
      final code = (error['code'] ?? 'unknown_error').toString();
      final context = error['context'] is Map<String, dynamic> ? error['context'] as Map<String, dynamic> : null;
      throw DeltaApiException(code, _describeError(code, context), context: context);
    }
    throw DeltaApiException('unknown_error', data['message']?.toString() ?? 'Unknown API error.');
  }

  String _describeError(String code, Map<String, dynamic>? context) {
    switch (code.toLowerCase()) {
      case 'ip_not_whitelisted_for_api_key':
        final ip = context?['client_ip'] ?? context?['ip'] ?? context?['allowed_ips'];
        return ip != null
            ? 'This request came from an IP ($ip) that is not whitelisted for your API key.'
            : 'This request came from an IP that is not whitelisted for your API key. '
                'Open Settings to see your current public IP and add it in Delta > API Management.';
      case 'invalidapikey':
        return 'API key not found. Make sure you created it on the Delta India (production) account, not the demo/testnet account.';
      case 'unauthorizedapiaccess':
        return 'This API key does not have Read Data permission enabled.';
      case 'signatureexpired':
        return 'Request signature expired — check that your device clock is accurate and synced.';
      default:
        return 'Delta Exchange API error: $code';
    }
  }
}
