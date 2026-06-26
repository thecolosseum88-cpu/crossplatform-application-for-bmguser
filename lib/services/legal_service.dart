import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = 'https://backend.bmgtelecom.com/api';

class LegalService {
  
  static Future<String> getTermsAndConditions() async {
    return _fetchLegalDoc('/legal/terms-and-conditions');
  }

  static Future<String> getPrivacyPolicy() async {
    return _fetchLegalDoc('/legal/privacy-policy');
  }

  static Future<String> _fetchLegalDoc(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      // The backend might return plain text HTML or a JSON object.
      // We try to parse it as JSON first.
      try {
        final body = jsonDecode(response.body);
        
        if (body is Map) {
          // Implement the exact fallback chain from the web app
          final content = body['body'] ?? body['content'] ?? body['data'] ?? body;
          
          if (content is String) return content;
          return jsonEncode(content); // Fallback if it's strangely a complex object
        }
        
        if (body is String) return body;
        return jsonEncode(body);
        
      } catch (e) {
        // If it fails to parse as JSON, it means the API returned raw HTML string directly
        return response.body;
      }
    }
    
    throw Exception('Failed to load legal document');
  }
}
