import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';

/// Displays an assistant loading indicator while awaiting an AI response.
class ChatLoadingBubble extends StatelessWidget {
  const ChatLoadingBubble({
    super.key,
    this.isArabic = true,
  });

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(16),
            ),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.secondaryColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                isArabic ? 'جاري صياغة الرد...' : 'Drafting response...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textColor.withValues(alpha: 0.75),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
