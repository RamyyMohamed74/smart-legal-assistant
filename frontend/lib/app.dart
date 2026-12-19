
import 'package:flutter/material.dart';

import 'app/theme/app_theme.dart';
import 'app/routing/app_routes.dart';

class SmartLegalAssistantApp extends StatelessWidget {
  const SmartLegalAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Legal Assistant',
      debugShowCheckedModeBanner: false,

      // Shared Midnight & Gold theme
      theme: AppTheme.lightTheme,

      // Starting route
      initialRoute: AppRoutes.home,

      // Available application routes
      routes: AppRoutes.routes,
    );
  }
}
