import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/delta_api_client.dart';
import '../core/storage/credentials_store.dart';

final credentialsStoreProvider = Provider<CredentialsStore>((ref) => CredentialsStore());

/// Single shared, mutable API client. Its api-key/secret are populated by
/// [SessionController] once secure storage has been read, and updated
/// again whenever the user saves new credentials from Settings.
final apiClientProvider = Provider<DeltaApiClient>((ref) => DeltaApiClient());

/// Whether the app currently has usable credentials loaded — drives the
/// splash-screen decision between the onboarding (API setup) screen and
/// the main dashboard shell.
final sessionControllerProvider = AsyncNotifierProvider<SessionController, bool>(SessionController.new);

class SessionController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final store = ref.read(credentialsStoreProvider);
    final (key, secret) = await store.read();
    if (key != null && secret != null && key.isNotEmpty && secret.isNotEmpty) {
      ref.read(apiClientProvider).updateCredentials(apiKey: key, apiSecret: secret);
      return true;
    }
    return false;
  }

  Future<void> saveCredentials({required String apiKey, required String apiSecret}) async {
    final store = ref.read(credentialsStoreProvider);
    await store.save(apiKey: apiKey, apiSecret: apiSecret);
    ref.read(apiClientProvider).updateCredentials(apiKey: apiKey, apiSecret: apiSecret);
    state = const AsyncValue.data(true);
  }

  Future<void> signOut() async {
    final store = ref.read(credentialsStoreProvider);
    await store.clear();
    ref.read(apiClientProvider).apiKey = null;
    ref.read(apiClientProvider).apiSecret = null;
    state = const AsyncValue.data(false);
  }
}
