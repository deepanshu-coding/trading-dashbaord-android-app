import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/delta_api_client.dart';
import '../../core/storage/ip_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';
import '../../widgets/enalisis_logo.dart';
import '../shell/main_shell.dart';

/// Doubles as the first-run onboarding screen and the "API & Security"
/// settings screen reached later from the shell. On first run it lands the
/// user straight into the dashboard on success; opened from Settings it
/// just pops back once credentials are updated.
class ApiSetupScreen extends ConsumerStatefulWidget {
  final bool isFirstRun;

  const ApiSetupScreen({super.key, this.isFirstRun = false});

  @override
  ConsumerState<ApiSetupScreen> createState() => _ApiSetupScreenState();
}

class _ApiSetupScreenState extends ConsumerState<ApiSetupScreen> {
  final _keyController = TextEditingController();
  final _secretController = TextEditingController();
  bool _obscureSecret = true;
  bool _saving = false;
  String? _errorMessage;

  String? _ipv4;
  String? _ipv6;
  bool _loadingIp = true;

  @override
  void initState() {
    super.initState();
    _loadIp();
  }

  Future<void> _loadIp() async {
    final service = IpService();
    final v4 = await service.fetchPublicIPv4();
    final v6 = await service.fetchPublicIPv6();
    if (!mounted) return;
    setState(() {
      _ipv4 = v4;
      _ipv6 = v6;
      _loadingIp = false;
    });
  }

  @override
  void dispose() {
    _keyController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _keyController.text.trim();
    final secret = _secretController.text.trim();
    if (key.isEmpty || secret.isEmpty) {
      setState(() => _errorMessage = 'Enter both the API key and API secret.');
      return;
    }

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    // Test the credentials with a single lightweight authenticated call
    // before persisting, so a typo doesn't get silently saved.
    final testClient = DeltaApiClient(apiKey: key, apiSecret: secret);
    try {
      await testClient.getAuthed('/v2/wallet/balances');
      await ref.read(sessionControllerProvider.notifier).saveCredentials(apiKey: key, apiSecret: secret);
      if (!mounted) return;
      if (widget.isFirstRun) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
      } else {
        Navigator.of(context).pop();
      }
    } on DeltaApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = 'Could not reach Delta Exchange. Check your internet connection.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _copyIp(String ip) {
    Clipboard.setData(ClipboardData(text: ip));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copied $ip')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.isFirstRun
          ? null
          : AppBar(title: const Text('API & Security')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            if (widget.isFirstRun) ...[
              Center(child: const EnalisisLogoMark(size: 76)),
              const SizedBox(height: 16),
              Center(child: const EnalisisWordmark(fontSize: 22)),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Connect your Delta Exchange India account',
                  style: AppTheme.sans(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 28),
            ],
            _sectionCard(
              title: '1. Whitelist this device\'s IP',
              child: _ipCard(),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              title: '2. Enter a read-only API key',
              subtitle:
                  'Create it at Delta Exchange (India) > Account > API Management. '
                  'Only "Read Data" permission is required — this app never places, edits, or cancels orders. '
                  'Make sure it is a production (mainnet) key, not a demo/testnet key.',
              child: Column(
                children: [
                  TextField(
                    controller: _keyController,
                    decoration: const InputDecoration(labelText: 'API Key'),
                    autocorrect: false,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _secretController,
                    decoration: InputDecoration(
                      labelText: 'API Secret',
                      suffixIcon: IconButton(
                        icon: Icon(_obscureSecret ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                        onPressed: () => setState(() => _obscureSecret = !_obscureSecret),
                      ),
                    ),
                    obscureText: _obscureSecret,
                    autocorrect: false,
                  ),
                ],
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.loss.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.loss.withOpacity(0.4)),
                ),
                child: Text(_errorMessage!, style: const TextStyle(color: AppColors.loss)),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Save & Connect'),
            ),
            if (!widget.isFirstRun) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  await ref.read(sessionControllerProvider.notifier).signOut();
                  if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text('Remove saved credentials'),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Credentials are stored only on this device, in Android\'s encrypted keystore-backed storage. '
              'They are never sent anywhere except directly to api.india.delta.exchange, signed per-request.',
              style: AppTheme.sans(size: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, String? subtitle, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTheme.sans(size: 15, weight: FontWeight.w700)),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle, style: AppTheme.sans(size: 12.5, color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _ipCard() {
    if (_loadingIp) {
      return const Row(
        children: [
          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 10),
          Text('Detecting your public IP…'),
        ],
      );
    }
    if (_ipv4 == null && _ipv6 == null) {
      return const Text('Could not detect your public IP — check your connection and reopen this screen.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add the address below to this key\'s IP whitelist in Delta > API Management.',
            style: AppTheme.sans(size: 12.5, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        if (_ipv4 != null) _ipRow('IPv4', _ipv4!),
        if (_ipv6 != null) ...[
          const SizedBox(height: 8),
          _ipRow('IPv6', _ipv6!),
        ],
      ],
    );
  }

  Widget _ipRow(String label, String ip) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceCardAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(label, style: AppTheme.sans(size: 11, color: AppColors.textMuted)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(ip, style: AppTheme.sans(size: 13.5, weight: FontWeight.w600), overflow: TextOverflow.ellipsis),
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 18),
            onPressed: () => _copyIp(ip),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
