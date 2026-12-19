import 'package:flutter_test/flutter_test.dart';

import 'package:smart_legal_assistant/app.dart';
import 'package:smart_legal_assistant/features/home/presentation/pages/home_page.dart';
import 'package:smart_legal_assistant/features/chat/presentation/pages/chat_page.dart';
import 'package:smart_legal_assistant/features/documents/presentation/pages/documents_page.dart';

void main() {
  // Test 1: Application starts on HomePage
  testWidgets('Home screen displays correctly', (tester) async {
    await tester.pumpWidget(const SmartLegalAssistantApp());

    expect(find.byType(HomePage), findsOneWidget);

    expect(
      find.text('Welcome to Smart Legal Assistant'),
      findsOneWidget,
    );

    expect(find.text('AI Legal Assistant'), findsOneWidget);
    expect(find.text('My Documents'), findsOneWidget);
  });

  // Test 2: Navigate from HomePage to ChatPage
  testWidgets('AI Legal Assistant button opens ChatPage',
      (tester) async {
    await tester.pumpWidget(const SmartLegalAssistantApp());

    await tester.tap(find.text('AI Legal Assistant'));

    // Wait for navigation animation to finish
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);

    expect(
      find.text('Your AI chat workspace will appear here.'),
      findsOneWidget,
    );
  });

  // Test 3: Navigate from HomePage to DocumentsPage
  testWidgets('My Documents button opens DocumentsPage',
      (tester) async {
    await tester.pumpWidget(const SmartLegalAssistantApp());

    await tester.tap(find.text('My Documents'));

    await tester.pumpAndSettle();

    expect(find.byType(DocumentsPage), findsOneWidget);

    expect(
      find.text('Your legal documents will appear here.'),
      findsOneWidget,
    );
  });

  // Test 4: Back navigation from ChatPage to HomePage
  testWidgets('Back button returns from ChatPage to HomePage',
      (tester) async {
    await tester.pumpWidget(const SmartLegalAssistantApp());

    await tester.tap(find.text('AI Legal Assistant'));
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);

    // Tap the AppBar back button
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(ChatPage), findsNothing);
  });

  // Test 5: Back navigation from DocumentsPage to HomePage
  testWidgets('Back button returns from DocumentsPage to HomePage',
      (tester) async {
    await tester.pumpWidget(const SmartLegalAssistantApp());

    await tester.tap(find.text('My Documents'));
    await tester.pumpAndSettle();

    expect(find.byType(DocumentsPage), findsOneWidget);

    // Tap the AppBar back button
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(DocumentsPage), findsNothing);
  });
}
