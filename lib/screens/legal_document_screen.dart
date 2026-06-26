import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../services/legal_service.dart';

class LegalDocumentScreen extends StatefulWidget {
  final String title;
  final bool isTermsAndConditions;

  const LegalDocumentScreen({
    Key? key,
    required this.title,
    this.isTermsAndConditions = true,
  }) : super(key: key);

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  String? _htmlContent;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchContent();
  }

  Future<void> _fetchContent() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final content = widget.isTermsAndConditions
          ? await LegalService.getTermsAndConditions()
          : await LegalService.getPrivacyPolicy();

      setState(() {
        _htmlContent = content;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'We encountered an error while loading the document. Please try again later.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading Document...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _fetchContent,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_htmlContent != null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Html(
          data: _htmlContent, // Parses and renders HTML tags!
          style: {
            "body": Style(
              fontSize: FontSize(16.0),
              color: Colors.black87,
            ),
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
