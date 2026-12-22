import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/models/chat_message.dart';
import '../../data/repositories/chat_repository.dart';
import '../widgets/chat_empty_state.dart';
import '../widgets/chat_error_banner.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/chat_loading_bubble.dart';
import '../widgets/chat_message_bubble.dart';

/// AI-powered Statement of Claim chat screen with Arabic RTL and English LTR support.
class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    this.repository,
    this.initialIsArabic = true,
  });

  final ChatRepository? repository;
  final bool initialIsArabic;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final ChatRepository _repository = widget.repository ??
      ApiChatRepository(
        baseUrl: const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://10.0.2.2:8000',
        ),
      );
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];
  late bool _isArabic = widget.initialIsArabic;
  String? _conversationId;
  bool _isLoading = false;
  String? _errorMessage;
  String? _failedMessageText;
  int _messageCounter = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _nextId() => 'msg-${++_messageCounter}';

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(
        ChatMessage(
          id: _nextId(),
          role: ChatRole.user,
          content: text,
          timestamp: DateTime.now(),
        ),
      );
      _errorMessage = null;
      _failedMessageText = null;
    });

    _scrollToBottom();
    await _requestAssistantReply(text);
  }

  Future<void> _retryFailedMessage() async {
    final failedText = _failedMessageText;
    if (failedText == null || _isLoading) return;
    await _requestAssistantReply(failedText);
  }

  Future<void> _requestAssistantReply(String messageText) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _scrollToBottom();

    try {
      final response = await _repository.sendMessage(
        ChatRequest(
          conversationId: _conversationId,
          message: messageText,
          contextType: 'statement_of_claim',
        ),
      );

      if (!mounted) return;
      setState(() {
        _conversationId = response.conversationId.isNotEmpty
            ? response.conversationId
            : _conversationId;
        _messages.add(
          ChatMessage(
            id: _nextId(),
            role: ChatRole.assistant,
            content: response.reply,
            timestamp: DateTime.now(),
          ),
        );
        _isLoading = false;
        _failedMessageText = null;
      });
      _scrollToBottom();
    } on ChatException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
        _failedMessageText = messageText;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _isArabic
            ? 'حدث خطأ أثناء الاتصال بالمساعد القانوني.'
            : 'Something went wrong while contacting the assistant.';
        _failedMessageText = messageText;
      });
    }
  }

  void _resetChat() {
    if (_isLoading) return;
    setState(() {
      _messages.clear();
      _conversationId = null;
      _errorMessage = null;
      _failedMessageText = null;
    });
  }

  void _toggleLanguage() {
    setState(() {
      _isArabic = !_isArabic;
    });
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = _messages.length + (_isLoading ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isArabic ? 'المساعد القانوني الذكي' : 'AI Legal Assistant',
        ),
        actions: [
          TextButton(
            onPressed: _toggleLanguage,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.secondaryColor,
            ),
            child: Text(_isArabic ? 'EN' : 'عربي'),
          ),
          if (_messages.isNotEmpty)
            IconButton(
              onPressed: _isLoading ? null : _resetChat,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: _isArabic ? 'محادثة جديدة' : 'New conversation',
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty && !_isLoading
                ? ChatEmptyState(
                    onPromptSelected: _sendMessage,
                    isArabic: _isArabic,
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        itemCount: itemCount,
                        itemBuilder: (context, index) {
                          if (_isLoading && index == _messages.length) {
                            return ChatLoadingBubble(isArabic: _isArabic);
                          }
                          return ChatMessageBubble(message: _messages[index]);
                        },
                      ),
                    ),
                  ),
          ),
          if (_errorMessage != null)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ChatErrorBanner(
                  message: _errorMessage!,
                  isArabic: _isArabic,
                  onRetry: _retryFailedMessage,
                  onDismiss: () {
                    setState(() {
                      _errorMessage = null;
                    });
                  },
                ),
              ),
            ),
          Container(
            color: AppTheme.surfaceColor,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ChatInputBar(
                  onSend: _sendMessage,
                  isSending: _isLoading,
                  isArabic: _isArabic,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}