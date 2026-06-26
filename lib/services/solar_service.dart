import '../core/api_client.dart';

class SolarService {
  final ApiClient _apiClient;

  SolarService(this._apiClient);

  Future<Map<String, dynamic>?> submitInquiry(Map<String, dynamic> payload) async {
    try {
      final response = await _apiClient.dio.post('/solar', data: payload);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('Solar Inquiry Error: $e');
      rethrow;
    }
  }
}
