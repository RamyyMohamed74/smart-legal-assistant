
import 'dart:async';

import 'package:flutter/material.dart';

class DocumentReviewPage extends StatefulWidget {
  const DocumentReviewPage({super.key});

  @override
  State<DocumentReviewPage> createState() =>
      _DocumentReviewPageState();
}

class _DocumentReviewPageState extends State<DocumentReviewPage> {
  bool isLoading = true;
  bool hasError = false;

  // Mock document information
  final String documentName = 'Statement_of_Claim.pdf';
  final String documentSize = '2.4 MB';

  // Mock extracted legal text
  final String extractedText =
      'The claimant entered into an agreement with the defendant '
      'on 15 March 2025. According to the agreement, the defendant '
      'was required to deliver the agreed services within the '
      'specified period. However, the defendant failed to fulfill '
      'the contractual obligations despite several formal requests '
      'made by the claimant.';

  // Mock AI-generated summary
  final String aiSummary =
      'This document describes a contractual dispute between '
      'the claimant and the defendant. The claimant alleges that '
      'the defendant failed to fulfill the agreed contractual '
      'obligations. The claimant is seeking appropriate legal '
      'remedies for the alleged breach of contract.';

  @override
  void initState() {
    super.initState();
    processDocument();
  }

  // Simulate document processing
  Future<void> processDocument() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Mock successful processing
    setState(() {
      isLoading = false;
      hasError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Review'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // Document information
                  Text(
                    'Review Your Document',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Review the extracted content and AI-generated summary.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 28),

                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.picture_as_pdf,
                        color: colors.secondary,
                        size: 36,
                      ),
                      title: Text(
                        documentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(documentSize),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Loading state
                  if (isLoading) ...[
                    const SizedBox(height: 40),

                    const Center(
                      child: CircularProgressIndicator(),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Processing your document...',
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Extracting text and generating AI summary.',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 40),
                  ]

                  // Error state
                  else if (hasError) ...[
                    Icon(
                      Icons.error_outline,
                      color: colors.error,
                      size: 52,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Processing Failed',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: processDocument,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ]

                  // Success state
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),

                          SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              'Document processed successfully!',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Extracted text section
                    _buildSection(
                      context,
                      title: 'Extracted Text',
                      icon: Icons.description_outlined,
                      content: extractedText,
                    ),

                    const SizedBox(height: 20),

                    // AI summary section
                    _buildSection(
                      context,
                      title: 'AI-Generated Summary',
                      icon: Icons.auto_awesome,
                      content: aiSummary,
                    ),

                    const SizedBox(height: 28),

                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back to Documents'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Reusable content section
  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String content,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [
                Icon(
                  icon,
                  color: colors.secondary,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              content,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
