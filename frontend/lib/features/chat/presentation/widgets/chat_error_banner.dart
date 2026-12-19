import 'package:flutter/material.dart';

import '../../data/models/chat_message.dart';

/// Displays a recoverable error message with a Retry action.
class ChatErrorBanner extends StatelessWidget {
  const ChatErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
    this.onDismiss,
    this.isArabic = true,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onDismiss;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textDirection = resolveTextDirection(
      message,
      fallback: isArabic ? TextDirection.rtl : TextDirection.ltr,
    );
    final isRtl = textDirection == TextDirection.rtl;

    return Directionality(
      textDirection: textDirection,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.error.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: colorScheme.error,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                textDirection: textDirection,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.error,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 36),
              ),
              child: Text(isRtl ? 'إعادة المحاولة' : 'Retry'),
            ),
            if (onDismiss != null)
              IconButton(
                onPressed: onDismiss,
                icon: const Icon(Icons.close, size: 18),
                tooltip: isRtl ? 'إغلاق' : 'Dismiss error',
                visualDensity: VisualDensity.compact,
                color: colorScheme.onErrorContainer,
              ),
          ],
        ),
      ),
    );
  }
}
