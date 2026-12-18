/// Represents who sent a message in the chat conversation.
enum ChatRole {
  user,
  assistant,
}

/// Immutable chat message displayed in the Statement of Claim chat UI.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  final String id;
  final ChatRole role;
  final String content;
  final DateTime timestamp;

  bool get isUser => role == ChatRole.user;
  bool get isAssistant => role == ChatRole.assistant;
}

/// Request payload for `POST /api/chat/messages`.
///
/// Aligned with `docs/API_CONTRACTS.md` (`conversationId`, `message`),
/// with an optional [contextType] field proposed for Statement of Claim scoping.
class ChatRequest {
  const ChatRequest({
    this.conversationId,
    required this.message,
    this.contextType,
  });

  final String? conversationId;
  final String message;
  final String? contextType;

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'message': message,
      if (contextType != null) 'contextType': contextType,
    };
  }
}

/// Response payload returned by `POST /api/chat/messages`.
class ChatResponse {
  const ChatResponse({
    required this.conversationId,
    required this.reply,
  });

  final String conversationId;
  final String reply;

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      conversationId: json['conversationId']?.toString() ?? '',
      reply: json['reply']?.toString() ?? '',
    );
  }
}

/// Error returned when a chat request fails (matching backend `{ status, message }`).
class ChatException implements Exception {
  const ChatException({
    required this.message,
    this.statusCode,
  });

  final int? statusCode;
  final String message;

  factory ChatException.fromJson(Map<String, dynamic> json) {
    return ChatException(
      statusCode: json['status'] is int ? json['status'] as int : null,
      message: json['message']?.toString() ?? 'An unexpected error occurred.',
    );
  }

  @override
  String toString() => message;
}
