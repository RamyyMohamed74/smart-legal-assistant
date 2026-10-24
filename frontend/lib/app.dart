
import 'package:flutter/material.dart';
import 'app/theme/app_theme.dart';

class SmartLegalAssistantApp extends StatelessWidget {
  const SmartLegalAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Legal Assistant',
      debugShowCheckedModeBanner: false,

      // Shared theme for the entire application.
      theme: AppTheme.lightTheme,

      home: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Legal Assistant'),
        ),
        body: const Center(
          child: Text(
            'Welcome to Smart Legal Assistant',
            style: TextStyle(fontSize: 22),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
