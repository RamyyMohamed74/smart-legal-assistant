import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/models/chat_message.dart';

/// Displays a single user or AI assistant message bubble with automatic RTL/LTR directionality.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
  });

  final ChatMessage message;

  String _formatTimestamp(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _copyContent(BuildContext context, bool isRtl) async {
    await Clipboard.setData(ClipboardData(text: message.content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isRtl ? 'تم نسخ الرد' : 'Response copied to clipboard',
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final textDirection = resolveTextDirection(message.content);
    final isRtl = textDirection == TextDirection.rtl;
    final maxBubbleWidth = (MediaQuery.sizeOf(context).width * 0.78)
        .clamp(240.0, 560.0);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Directionality(
          textDirection: textDirection,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isUser ? AppTheme.primaryColor : AppTheme.surfaceColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
              border: isUser
                  ? null
                  : Border.all(color: AppTheme.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isUser) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.balance,
                        size: 16,
                        color: AppTheme.secondaryColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isRtl ? 'المساعد القانوني الذكي' : 'AI Legal Assistant',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _copyContent(context, isRtl),
                        icon: const Icon(Icons.copy_outlined, size: 16),
                        tooltip: isRtl ? 'نسخ الرد' : 'Copy response',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        color: AppTheme.textColor.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
                SelectableText(
                  message.content,
                  textDirection: textDirection,
                  textAlign: isRtl ? TextAlign.right : TextAlign.left,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isUser ? Colors.white : AppTheme.textColor,
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    _formatTimestamp(message.timestamp),
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isUser
                              ? Colors.white.withValues(alpha: 0.7)
                              : AppTheme.textColor.withValues(alpha: 0.55),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
