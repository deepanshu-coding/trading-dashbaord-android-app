/// Raised for any non-success response from the Delta Exchange API, or for
/// local network/transport failures. [code] mirrors Delta's `error.code`
/// where available (e.g. `ip_not_whitelisted_for_api_key`,
/// `InvalidApiKey`, `SignatureExpired`, `UnauthorizedApiAccess`).
class DeltaApiException implements Exception {
  final String code;
  final String message;
  final Map<String, dynamic>? context;

  DeltaApiException(this.code, this.message, {this.context});

  bool get isIpNotWhitelisted =>
      code.toLowerCase().contains('ip_not_whitelisted') || code.toLowerCase().contains('ipnotwhitelisted');

  bool get isInvalidKey => code.toLowerCase().contains('invalidapikey');

  bool get isUnauthorized => code.toLowerCase().contains('unauthorized');

  bool get isSignatureExpired => code.toLowerCase().contains('signatureexpired');

  bool get isCredentialsMissing => code == 'credentials_missing';

  @override
  String toString() => 'DeltaApiException($code): $message';
}
