import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';

/// Welcome state shown before any messages are sent in the chat.
class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({
    super.key,
    required this.onPromptSelected,
    this.isArabic = true,
  });

  final ValueChanged<String> onPromptSelected;
  final bool isArabic;

  static const List<String> _arabicPrompts = [
    'صياغة دعوى إخلال بعقد',
    'ما البيانات المطلوبة لصحيفة الدعوى؟',
    'صياغة دعوى مطالبة بفاتورة غير مدفوعة',
  ];

  static const List<String> _englishPrompts = [
    'Draft a breach of contract claim',
    'What details do I need for a Statement of Claim?',
    'Help me structure an unpaid invoice claim',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prompts = isArabic ? _arabicPrompts : _englishPrompts;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.gavel_rounded,
                    size: 36,
                    color: AppTheme.secondaryColor,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isArabic
                      ? 'مساعد صياغة صحيفة الدعوى'
                      : 'Statement of Claim Assistant',
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  isArabic
                      ? 'شاركني أطراف النزاع، الوقائع بالتواريخ، والطلبات وسأساعدك في صياغة صحيفة دعوى منظمة.'
                      : 'Share the parties, key facts, and sought remedy to draft '
                          'and refine your Statement of Claim.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textColor.withValues(alpha: 0.8),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: prompts.map((prompt) {
                    return ActionChip(
                      label: Text(prompt),
                      onPressed: () => onPromptSelected(prompt),
                      backgroundColor: AppTheme.surfaceColor,
                      side: const BorderSide(color: AppTheme.borderColor),
                      labelStyle: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
