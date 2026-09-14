import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_colors.dart';

class ErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;

  const ErrorView({super.key, required this.error, this.onRetry, this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    final isIpIssue = error is DeltaApiException && (error as DeltaApiException).isIpNotWhitelisted;
    final isCredsMissing = error is DeltaApiException && (error as DeltaApiException).isCredentialsMissing;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isIpIssue ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
              color: AppColors.warning,
              size: 40,
            ),
            const SizedBox(height: 16),
            Text(
              error is DeltaApiException ? (error as DeltaApiException).message : error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              alignment: WrapAlignment.center,
              children: [
                if ((isIpIssue || isCredsMissing) && onOpenSettings != null)
                  FilledButton(onPressed: onOpenSettings, child: const Text('Open Settings')),
                if (onRetry != null)
                  OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
