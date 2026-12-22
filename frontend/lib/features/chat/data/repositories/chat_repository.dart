import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

/// Abstraction for sending Statement of Claim chat messages to the backend or a mock.
abstract class ChatRepository {
  Future<ChatResponse> sendMessage(ChatRequest request);
}

/// Mock implementation of [ChatRepository] supporting Arabic and English
/// Statement of Claim conversations for offline UI development and testing.
class MockChatRepository implements ChatRepository {
  MockChatRepository({
    this.responseDelay = const Duration(milliseconds: 900),
  });

  final Duration responseDelay;
  int _conversationCounter = 1;
  final Map<String, List<String>> _sessionFacts = {};

  @override
  Future<ChatResponse> sendMessage(ChatRequest request) async {
    await Future<void>.delayed(responseDelay);

    final trimmed = request.message.trim();
    final lower = trimmed.toLowerCase();
    final isArabic = containsArabicText(trimmed);

    // Allow manual testing of error & retry state during QA.
    if (lower.contains('simulate error') ||
        lower == '[error]' ||
        trimmed.contains('محاكاة خطأ') ||
        trimmed == 'خطأ') {
      throw ChatException(
        statusCode: 503,
        message: isArabic
            ? 'تعذر الاتصال بخدمة المساعد القانوني. حاول مرة أخرى.'
            : 'Unable to reach the AI legal service. Please try again.',
      );
    }

    final conversationId =
        request.conversationId ?? 'mock-conv-${_conversationCounter++}';
    final history = _sessionFacts.putIfAbsent(conversationId, () => []);
    history.add(trimmed);

    final reply = isArabic
        ? _buildArabicReply(trimmed, history)
        : _buildEnglishReply(lower, trimmed, history);

    return ChatResponse(
      conversationId: conversationId,
      reply: reply,
    );
  }

  String _buildArabicReply(String message, List<String> history) {
    if (message.contains('بيانات') ||
        message.contains('مطلوب') ||
        message.contains('عناصر') ||
        message.contains('شروط') ||
        message.contains('تفاصيل') ||
        message.contains('ازاي') ||
        message.contains('كيف')) {
      return 'لإعداد صحيفة دعوى واضحة ومنظمة، يرجى مشاركة البيانات التالية:\n\n'
          '1. أطراف الدعوى: الاسم الكامل والصفة للمدعي والمدعى عليه.\n'
          '2. المحكمة المختصة: الجهة القضائية المرفوعة أمامها الدعوى.\n'
          '3. الوقائع والتواريخ: ملخص ما حدث والأحداث المرتبطة بالنزاع.\n'
          '4. الأساس القانوني: البنود التعاقدية أو المواد القانونية المستند إليها.\n'
          '5. الطلبات: المبلغ المطالب به أو التعويض والمصاريف القضائية.\n\n'
          'اكتب أي تفاصيل متوفرة لديك الآن وسأقوم بصياغة المسودة لك.';
    }

    final isGreeting = (message.contains('سلام') ||
            message.contains('اهلا') ||
            message.contains('أهلا') ||
            message.contains('مرحبا') ||
            message.contains('ازيك') ||
            message.contains('صباح') ||
            message.contains('مساء')) &&
        history.length == 1 &&
        message.length < 30;

    if (isGreeting) {
      return 'أهلاً بك! أنا المساعد القانوني لصياغة صحيفة الدعوى.\n\n'
          'احكيلي باختصار عن موضوع النزاع (مثلاً: إخلال بعقد، فاتورة غير مدفوعة، نزاع إيجار، أو مطالبة مالية) '
          'مع ذكر الأطراف والمبلغ المطلوب، وسأجهز لك مسودة أولية للصحيفة.';
    }

    if (message.contains('دعوى') ||
        message.contains('صحيفة') ||
        message.contains('صياغة') ||
        message.contains('عقد') ||
        message.contains('ايجار') ||
        message.contains('إيجار') ||
        message.contains('فاتورة') ||
        message.contains('شيك') ||
        message.contains('مبلغ') ||
        message.contains('فلوس') ||
        message.contains('تعويض') ||
        message.contains('مدعي') ||
        message.contains('مدعى') ||
        history.length > 1) {
      final factsSummary = history.map((item) => '• $item').join('\n');
      return 'إليك مسودة مبدئية لصحيفة الدعوى بناءً على ما ذكرته:\n\n'
          'صحيفة دعوى (مسودة مبدئية)\n'
          '1. أطراف الدعوى\n'
          '• المدعي: [الاسم الكامل للمدعي]\n'
          '• المدعى عليه: [الاسم الكامل للمدعى عليه]\n\n'
          '2. ملخص الوقائع\n'
          '$factsSummary\n\n'
          '3. الأساس القانوني\n'
          '• الإخلال بالالتزام التعاقدي / عدم الوفاء بالالتزام المتفق عليه.\n\n'
          '4. الطلبات\n'
          '• إلزام المدعى عليه بأداء المبلغ أو تنفيذ الالتزام محل المطالبة.\n'
          '• إلزامه بالفوائد القانونية والمصاريف ومقابل أتعاب المحاماة.\n\n'
          'يمكنك إرسال الأسماء الدقيقة والتواريخ والمبلغ لتنقيح هذه المسودة.';
    }

    return 'تم استلام رسالتك: "$message"\n\n'
        'لأتمكن من صياغة صحيفة الدعوى بدقة، يرجى توضيح:\n'
        '• من هم أطراف النزاع (المدعي والمدعى عليه)؟\n'
        '• ما الذي حدث ومتى؟\n'
        '• ما هو المبلغ أو الحكم المطلوب من المحكمة؟';
  }

  String _buildEnglishReply(
    String lower,
    String originalMessage,
    List<String> history,
  ) {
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
        lower.contains('invoice') ||
        history.length > 1) {
      final factsSummary = history.map((item) => '• $item').join('\n');
      return 'Here is an initial Statement of Claim draft based on your input:\n\n'
          'STATEMENT OF CLAIM (DRAFT)\n'
          '1. Parties\n'
          '• Plaintiff: [Plaintiff Full Name]\n'
          '• Defendant: [Defendant Full Name]\n\n'
          '2. Summary of Facts\n'
          '$factsSummary\n\n'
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
/// Real HTTP implementation of [ChatRepository] aligned with docs/CHAT_API_CONTRACT.md
class ApiChatRepository implements ChatRepository {
  ApiChatRepository({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client();

  /// Example: 'http://127.0.0.1:8000' (Web/Desktop) or 'http://10.0.2.2:8000' (Android Emulator)
  final String baseUrl;
  final http.Client _client;
  final Duration timeout;

  @override
  Future<ChatResponse> sendMessage(ChatRequest request) async {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final uri = Uri.parse('$cleanBase/api/chat/messages');

    try {
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'conversationId': request.conversationId,
              'message': request.message.trim(),
              'contextType': 'statement_of_claim',
            }),
          )
          .timeout(timeout);

      final Map<String, dynamic> data = _tryDecodeJson(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final conversationId = data['conversationId']?.toString() ?? '';
        final reply = data['reply']?.toString() ?? '';

        if (reply.isEmpty) {
          throw const ChatException(
            statusCode: 500,
            message: 'Received an empty response from the AI service.',
          );
        }

        return ChatResponse(
          conversationId: conversationId,
          reply: reply,
        );
      }

      // Error response (4xx / 5xx)
      final errorMessage = data['message']?.toString() ??
          'Unable to reach the AI legal service. Please try again.';
      throw ChatException(
        statusCode: response.statusCode,
        message: errorMessage,
      );
    } on TimeoutException {
      throw const ChatException(
        statusCode: 504,
        message: 'The request timed out. Please try again.',
      );
    } on SocketException {
      throw const ChatException(
        statusCode: 503,
        message: 'No internet connection or backend server is unreachable.',
      );
    } on ChatException {
      rethrow;
    } catch (e) {
      throw ChatException(
        statusCode: 500,
        message: 'Unexpected error: $e',
      );
    }
  }

  Map<String, dynamic> _tryDecodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return const {};
  }
}
