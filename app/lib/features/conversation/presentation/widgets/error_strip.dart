import 'package:flutter/material.dart';

import 'package:linguabridge/core/network/app_error.dart';

class ErrorStrip extends StatelessWidget {
  const ErrorStrip({super.key, required this.error, this.onRetry});

  final AppError error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final _ErrorCopy copy = _copyFor(error);

    return Semantics(
      liveRegion: true,
      label: 'Error: ${copy.title}. ${copy.detail}. Retry, button.',
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(copy.icon, color: colorScheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    copy.title,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    copy.detail,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onErrorContainer.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(copy.action),
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.errorContainer,
                backgroundColor: colorScheme.onErrorContainer,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCopy {
  const _ErrorCopy(this.icon, this.title, this.detail, this.action);

  final IconData icon;
  final String title;
  final String detail;
  final String action;
}

_ErrorCopy _copyFor(AppError error) {
  if (error is Offline) {
    return const _ErrorCopy(
      Icons.wifi_off_rounded,
      'You\'re offline',
      'Check your connection and try again',
      'Retry',
    );
  }
  if (error is Timeout) {
    return const _ErrorCopy(
      Icons.schedule_rounded,
      'That took too long',
      'The translation timed out',
      'Retry',
    );
  }
  if (error is RateLimited) {
    return const _ErrorCopy(
      Icons.hourglass_top_rounded,
      'Please wait a moment',
      'Too many requests',
      'Wait',
    );
  }
  return const _ErrorCopy(
    Icons.error_rounded,
    'Something did not work',
    'Please try again',
    'Retry',
  );
}
