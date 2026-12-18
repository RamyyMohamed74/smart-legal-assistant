import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_legal_assistant/app/theme/app_theme.dart';
import 'package:smart_legal_assistant/features/chat/data/models/chat_message.dart';
import 'package:smart_legal_assistant/features/chat/data/repositories/chat_repository.dart';
import 'package:smart_legal_assistant/features/chat/presentation/pages/chat_page.dart';
import 'package:smart_legal_assistant/features/chat/presentation/widgets/chat_error_banner.dart';
import 'package:smart_legal_assistant/features/chat/presentation/widgets/chat_loading_bubble.dart';

class _ControlledChatRepository implements ChatRepository {
  _ControlledChatRepository(this._handler);

  final Future<ChatResponse> Function(ChatRequest request) _handler;
  final List<ChatRequest> capturedRequests = [];

  @override
  Future<ChatResponse> sendMessage(ChatRequest request) {
    capturedRequests.add(request);
    return _handler(request);
  }
}

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: child,
  );
}

void main() {
  group('Chat API models', () {
    test('ChatRequest serializes matching backend API contract', () {
      const request = ChatRequest(
        conversationId: null,
        message: 'Explain this clause',
        contextType: 'statement_of_claim',
      );

      expect(request.toJson(), {
        'conversationId': null,
        'message': 'Explain this clause',
        'contextType': 'statement_of_claim',
      });
    });

    test('ChatResponse deserializes conversationId and reply', () {
      final response = ChatResponse.fromJson({
        'conversationId': '456',
        'reply': 'Here is your draft.',
      });

      expect(response.conversationId, '456');
      expect(response.reply, 'Here is your draft.');
    });
  });

  group('ChatPage widget behavior', () {
    testWidgets('shows Statement of Claim empty state and suggested prompts',
        (tester) async {
      await tester.pumpWidget(_wrapWithApp(const ChatPage()));

      expect(find.text('Statement of Claim Assistant'), findsOneWidget);
      expect(find.text('Draft a breach of contract claim'), findsOneWidget);
    });

    testWidgets('sends message, displays loading state, and renders AI reply',
        (tester) async {
      final completer = Completer<ChatResponse>();
      final repo = _ControlledChatRepository((_) => completer.future);

      await tester.pumpWidget(_wrapWithApp(ChatPage(repository: repo)));

      await tester.enterText(
        find.byType(TextField),
        'Draft a breach of contract claim',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Send message'));
      await tester.pump();

      expect(find.text('Draft a breach of contract claim'), findsOneWidget);
      expect(find.byType(ChatLoadingBubble), findsOneWidget);

      completer.complete(
        const ChatResponse(
          conversationId: 'conv-1',
          reply: 'Mock Statement of Claim draft ready.',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ChatLoadingBubble), findsNothing);
      expect(find.text('Mock Statement of Claim draft ready.'), findsOneWidget);
      expect(repo.capturedRequests.single.conversationId, isNull);
    });

    testWidgets('shows error banner on failure and succeeds on Retry',
        (tester) async {
      var attempt = 0;
      final repo = _ControlledChatRepository((request) async {
        attempt++;
        if (attempt == 1) {
          throw const ChatException(
            statusCode: 503,
            message: 'Service temporarily unavailable.',
          );
        }
        return const ChatResponse(
          conversationId: 'conv-2',
          reply: 'Recovered Statement of Claim response.',
        );
      });

      await tester.pumpWidget(_wrapWithApp(ChatPage(repository: repo)));

      await tester.tap(find.text('Draft a breach of contract claim'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatErrorBanner), findsOneWidget);
      expect(find.text('Service temporarily unavailable.'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatErrorBanner), findsNothing);
      expect(
        find.text('Recovered Statement of Claim response.'),
        findsOneWidget,
      );
      expect(repo.capturedRequests.length, 2);
    });

    testWidgets('does not send whitespace-only messages', (tester) async {
      final repo = _ControlledChatRepository(
        (_) async => const ChatResponse(conversationId: '1', reply: 'ok'),
      );

      await tester.pumpWidget(_wrapWithApp(ChatPage(repository: repo)));

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      await tester.tap(find.byTooltip('Send message'));
      await tester.pump();

      expect(repo.capturedRequests, isEmpty);
      expect(find.text('Statement of Claim Assistant'), findsOneWidget);
    });
  });
}
