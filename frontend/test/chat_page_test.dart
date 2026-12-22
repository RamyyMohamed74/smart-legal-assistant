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
  group('Chat API models and directionality', () {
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

    test('resolveTextDirection detects RTL for Arabic and LTR for English', () {
      expect(
        resolveTextDirection('صياغة صحيفة دعوى إخلال بعقد'),
        TextDirection.rtl,
      );
      expect(
        resolveTextDirection('Draft a breach of contract claim'),
        TextDirection.ltr,
      );
      expect(
        resolveTextDirection('صحيفة دعوى Statement of Claim'),
        TextDirection.rtl,
      );
      expect(
        resolveTextDirection('12345', fallback: TextDirection.rtl),
        TextDirection.rtl,
      );
    });
  });

  group('ChatPage widget behavior', () {
    testWidgets('shows Arabic empty state by default and switches to English',
        (tester) async {
      await tester.pumpWidget(_wrapWithApp(const ChatPage()));

      expect(find.text('مساعد صياغة صحيفة الدعوى'), findsOneWidget);
      expect(find.text('صياغة دعوى إخلال بعقد'), findsOneWidget);

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      expect(find.text('Statement of Claim Assistant'), findsOneWidget);
      expect(find.text('Draft a breach of contract claim'), findsOneWidget);
    });

    testWidgets(
        'renders Arabic user and assistant messages with RTL directionality',
        (tester) async {
      final repo = MockChatRepository(
        responseDelay: const Duration(milliseconds: 10),
      );

      await tester.pumpWidget(_wrapWithApp(ChatPage(repository: repo)));

      const userPrompt = 'عاوز أعمل صياغة دعوى إخلال بعقد إيجار';
      await tester.enterText(find.byType(TextField), userPrompt);
      await tester.pump();

      final inputField = tester.widget<TextField>(find.byType(TextField));
      expect(inputField.textDirection, TextDirection.rtl);

      await tester.tap(find.byTooltip('إرسال الرسالة'));
      await tester.pump();

      expect(find.byType(ChatLoadingBubble), findsOneWidget);

      final userText = tester.widget<SelectableText>(
        find.ancestor(
          of: find.text(userPrompt),
          matching: find.byType(SelectableText),
        ),
      );
      expect(userText.textDirection, TextDirection.rtl);
      expect(userText.textAlign, TextAlign.right);

      await tester.pumpAndSettle();

      expect(find.byType(ChatLoadingBubble), findsNothing);
      final assistantFinder = find.ancestor(
        of: find.textContaining('صحيفة دعوى (مسودة مبدئية)'),
        matching: find.byType(SelectableText),
      );
      expect(assistantFinder, findsOneWidget);
      final assistantText = tester.widget<SelectableText>(assistantFinder);
      expect(assistantText.textDirection, TextDirection.rtl);
      expect(assistantText.textAlign, TextAlign.right);
    });

    testWidgets(
        'sends English message with LTR direction, shows loading, and renders reply',
        (tester) async {
      final completer = Completer<ChatResponse>();
      final repo = _ControlledChatRepository((_) => completer.future);

      await tester.pumpWidget(
        _wrapWithApp(ChatPage(repository: repo, initialIsArabic: false)),
      );

      await tester.enterText(
        find.byType(TextField),
        'Draft a breach of contract claim',
      );
      await tester.pump();

      final inputField = tester.widget<TextField>(find.byType(TextField));
      expect(inputField.textDirection, TextDirection.ltr);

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
      final replyText = tester.widget<SelectableText>(
        find.ancestor(
          of: find.text('Mock Statement of Claim draft ready.'),
          matching: find.byType(SelectableText),
        ),
      );
      expect(replyText.textDirection, TextDirection.ltr);
      expect(replyText.textAlign, TextAlign.left);
      expect(repo.capturedRequests.single.conversationId, isNull);
    });

    testWidgets('shows Arabic error banner on failure and succeeds on Retry',
        (tester) async {
      var attempt = 0;
      final repo = _ControlledChatRepository((request) async {
        attempt++;
        if (attempt == 1) {
          throw const ChatException(
            statusCode: 503,
            message: 'تعذر الاتصال بالمساعد القانوني.',
          );
        }
        return const ChatResponse(
          conversationId: 'conv-2',
          reply: 'تم استرجاع المسودة بنجاح.',
        );
      });

      await tester.pumpWidget(_wrapWithApp(ChatPage(repository: repo)));

      await tester.tap(find.text('صياغة دعوى إخلال بعقد'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatErrorBanner), findsOneWidget);
      expect(find.text('تعذر الاتصال بالمساعد القانوني.'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatErrorBanner), findsNothing);
      expect(find.text('تم استرجاع المسودة بنجاح.'), findsOneWidget);
      expect(repo.capturedRequests.length, 2);
    });

    testWidgets('does not send whitespace-only messages', (tester) async {
      final repo = _ControlledChatRepository(
        (_) async => const ChatResponse(conversationId: '1', reply: 'ok'),
      );

      await tester.pumpWidget(_wrapWithApp(ChatPage(repository: repo)));

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      await tester.tap(find.byTooltip('إرسال الرسالة'));
      await tester.pump();

      expect(repo.capturedRequests, isEmpty);
      expect(find.text('مساعد صياغة صحيفة الدعوى'), findsOneWidget);
    });
  });
}
