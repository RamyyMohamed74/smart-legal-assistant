
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_legal_assistant/app.dart';

void main() {
  testWidgets('Smart Legal Assistant welcome screen test', (
    WidgetTester tester,
  ) async {
    // Build our application.
    await tester.pumpWidget(const SmartLegalAssistantApp());

    // Verify the application title.
    expect(find.text('Smart Legal Assistant'), findsOneWidget);

    // Verify the welcome message.
    expect(
      find.text('Welcome to Smart Legal Assistant'),
      findsOneWidget,
    );

    // Verify that the application has an AppBar.
    expect(find.byType(AppBar), findsOneWidget);
  });
}
