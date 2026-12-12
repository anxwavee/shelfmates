import 'package:flutter/material.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/ui/error_message.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return _CenteredMessage(
      icon: icon,
      message: message,
      action: label == null
          ? null
          : FilledButton.tonal(onPressed: onAction, child: Text(label)),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.onBack,
  });

  final ApiException error;
  final VoidCallback onRetry;

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final back = onBack;
    final showBack = error is NotFoundException && back != null;
    return _CenteredMessage(
      icon: switch (error) {
        NoConnectionException() => Icons.wifi_off,
        NotFoundException() => Icons.search_off,
        _ => Icons.error_outline,
      },
      message: errorMessage(error),
      action: showBack
          ? FilledButton.tonal(onPressed: back, child: const Text('Go back'))
          : FilledButton(onPressed: onRetry, child: const Text('Retry')),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final button = action;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (button != null) ...[const SizedBox(height: 16), button],
          ],
        ),
      ),
    );
  }
}

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: colors.onTertiaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Offline: showing saved books, they may be out of date.',
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
