
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';

import '../../../../app/routing/app_routes.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.balance,
            color: AppTheme.secondaryColor,
            size: 26,
            ),
            SizedBox(width: 10),
            Text(
              'Smart Legal Assistant',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color.fromARGB(255, 200, 169, 107),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Premium legal icon
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.gavel,
                      size: 44,
                      color: AppTheme.secondaryColor,
                    ),
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'Welcome to Smart Legal Assistant',
                    style: Theme.of(context).textTheme.headlineLarge,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Your AI-powered virtual law office',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textColor,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 36),

                  // AI assistant button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.chat);
                      },
                      icon: const Icon(Icons.chat_outlined),
                      label: const Text('AI Legal Assistant'),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Documents button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.documents);
                      },
                      icon: const Icon(
                        Icons.description_outlined,
                      ),
                      label: const Text('My Documents'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
