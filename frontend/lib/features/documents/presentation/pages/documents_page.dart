
import 'package:flutter/material.dart';
import 'document_review_page.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  // Mock document data
  String? selectedFileName;
  String? selectedFileType;
  String? selectedFileSize;

  // Temporary document selection (UI only)
  void selectDocument() {
    setState(() {
      selectedFileName = 'Statement_of_Claim.pdf';
      selectedFileType = 'PDF Document';
      selectedFileSize = '2.4 MB';
    });
  }

  void removeDocument() {
    setState(() {
      selectedFileName = null;
      selectedFileType = null;
      selectedFileSize = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Documents'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Page heading
                  Text(
                    'Upload Legal Document',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Upload your legal documents to extract text, '
                    'generate summaries, and review AI results.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  // Upload area
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: colors.secondary,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 64,
                          color: colors.secondary,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'Upload Your Document',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Select a legal document to get started.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 24),

                        ElevatedButton.icon(
                          onPressed: selectDocument,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Select Document'),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Supported format: PDF, DOCX',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Selected document information
                  if (selectedFileName != null) ...[
                    Text(
                      'Selected Document',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.outline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.picture_as_pdf,
                            size: 40,
                            color: colors.secondary,
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedFileName!,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  '$selectedFileType • $selectedFileSize',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            onPressed: removeDocument,
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Remove document',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Navigate to Document Review screen
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const DocumentReviewPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Continue to Review'),
                      ),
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
}
