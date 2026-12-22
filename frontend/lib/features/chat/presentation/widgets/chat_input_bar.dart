import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/models/chat_message.dart';

/// Bottom composer bar with automatic RTL/LTR input direction and send button.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.onSend,
    this.isSending = false,
    this.isArabic = true,
  });

  final ValueChanged<String> onSend;
  final bool isSending;
  final bool isArabic;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;
  late TextDirection _inputDirection =
      widget.isArabic ? TextDirection.rtl : TextDirection.ltr;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(covariant ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isArabic != widget.isArabic &&
        _controller.text.trim().isEmpty) {
      _inputDirection =
          widget.isArabic ? TextDirection.rtl : TextDirection.ltr;
    }
  }

  void _handleTextChanged() {
    final text = _controller.text;
    final hasNonEmptyText = text.trim().isNotEmpty;
    final nextDirection = resolveTextDirection(
      text,
      fallback: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
    );

    if (hasNonEmptyText != _hasText || nextDirection != _inputDirection) {
      setState(() {
        _hasText = hasNonEmptyText;
        _inputDirection = nextDirection;
      });
    }
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isSending) return;
    _controller.clear();
    widget.onSend(text);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = _hasText && !widget.isSending;
    final barDirection =
        widget.isArabic ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: barDirection,
      child: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surfaceColor,
          border: Border(
            top: BorderSide(color: AppTheme.borderColor),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !widget.isSending,
                  minLines: 1,
                  maxLines: 4,
                  textDirection: _inputDirection,
                  textAlign: _inputDirection == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: widget.isArabic
                        ? 'اكتب تفاصيل الدعوى أو سؤالك القانوني...'
                        : 'Describe your Statement of Claim...',
                    hintTextDirection: barDirection,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 48,
                height: 48,
                child: IconButton.filled(
                  onPressed: canSend ? _submit : null,
                  tooltip: widget.isArabic ? 'إرسال الرسالة' : 'Send message',
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.secondaryColor,
                    disabledBackgroundColor: AppTheme.borderColor,
                    disabledForegroundColor:
                        AppTheme.textColor.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
