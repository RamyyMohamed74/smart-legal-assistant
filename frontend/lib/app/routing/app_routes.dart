
import 'package:flutter/material.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/documents/presentation/pages/documents_page.dart';

class AppRoutes {
  AppRoutes._();

  // Route names
  static const String home = '/';
  static const String chat = '/chat';
  static const String documents = '/documents';

  // Route configuration
  static Map<String, WidgetBuilder> get routes {
    return {
      home: (context) => const HomePage(),
      chat: (context) => const ChatPage(),
      documents: (context) => const DocumentsPage(),
    };
  }
}
