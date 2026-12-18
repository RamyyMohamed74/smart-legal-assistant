import '../models/chat_message.dart';

/// Abstraction for sending Statement of Claim chat messages to the backend or a mock.
abstract class ChatRepository {
  Future<ChatResponse> sendMessage(ChatRequest request);
}

/// Mock implementation of [ChatRepository] for offline UI development and testing.
class MockChatRepository implements ChatRepository {
  MockChatRepository({
    this.responseDelay = const Duration(milliseconds: 900),
  });

  final Duration responseDelay;
  int _conversationCounter = 1;

  @override
  Future<ChatResponse> sendMessage(ChatRequest request) async {
    await Future<void>.delayed(responseDelay);

    final trimmed = request.message.trim();
    final lower = trimmed.toLowerCase();

    // Allow manual testing of error & retry state during QA.
    if (lower.contains('simulate error') || lower == '[error]') {
      throw const ChatException(
        statusCode: 503,
        message: 'Unable to reach the AI legal service. Please try again.',
      );
    }

    final conversationId =
        request.conversationId ?? 'mock-conv-${_conversationCounter++}';

    return ChatResponse(
      conversationId: conversationId,
      reply: _buildMockReply(lower, trimmed),
    );
  }

  String _buildMockReply(String lower, String originalMessage) {
    if (lower.contains('need') ||
        lower.contains('detail') ||
        lower.contains('structure') ||
        lower.contains('required')) {
      return 'To prepare a clear Statement of Claim, please share:\n\n'
          '1. Parties: Full names and roles of the Plaintiff (Claimant) and Defendant.\n'
          '2. Jurisdiction: The court or tribunal where the claim will be filed.\n'
          '3. Material Facts: Key dates, agreements, and what happened.\n'
          '4. Legal Grounds: Contract terms or legal obligations that were breached.\n'
          '5. Relief Sought: Compensation amount, specific performance, or costs.\n\n'
          'Share any of these details and I will draft the claim sections for you.';
    }

    if (lower.contains('draft') ||
        lower.contains('breach') ||
        lower.contains('contract') ||
        lower.contains('payment') ||
        lower.contains('claim') ||
        lower.contains('invoice')) {
      return 'Here is an initial Statement of Claim draft based on your input:\n\n'
          'STATEMENT OF CLAIM (DRAFT)\n'
          '1. Parties\n'
          '• Plaintiff: [Plaintiff Full Name]\n'
          '• Defendant: [Defendant Full Name]\n\n'
          '2. Summary of Facts\n'
          '• Based on your description ("$originalMessage"), the parties entered into '
          'a binding obligation which the Defendant failed to perform as agreed.\n\n'
          '3. Legal Basis\n'
          '• Breach of contractual obligation / failure to fulfill agreed duties.\n\n'
          '4. Relief Sought\n'
          '• Principal sum or remedy: [Amount / Remedy]\n'
          '• Applicable legal interest and court costs.\n\n'
          'Reply with the exact names, dates, and claim amount to refine this draft.';
    }

    return 'I can help you draft and refine your Statement of Claim.\n\n'
        'You mentioned: "$originalMessage"\n\n'
        'To build the formal draft, tell me:\n'
        '• Who is bringing the claim and against whom?\n'
        '• What happened and on what dates?\n'
        '• What specific outcome or compensation are you seeking?';
  }
}
