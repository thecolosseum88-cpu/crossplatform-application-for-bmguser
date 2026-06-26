import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/api_endpoints.dart';

class AadhaarService {
  final ApiClient apiClient;
  AadhaarService(this.apiClient);

  Future<List<Map<String, dynamic>>> fetchStores() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.cscStore);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        return [];
      }
      throw Exception('Failed to fetch stores: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to fetch stores: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchServices() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.cscService);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        return [];
      }
      throw Exception('Failed to fetch services: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to fetch services: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchSlots(String storeId, String date) async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.cscSlotForStore(storeId, date));
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        return [];
      }
      throw Exception('Failed to fetch slots: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to fetch slots: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchAvailability(String storeId, String date) async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.cscAvailability(storeId, date));
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
        return [];
      }
      throw Exception('Failed to fetch availability: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to fetch availability: $e');
    }
  }

  Future<Map<String, dynamic>> bookAppointment(Map<String, dynamic> data) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.cscBooking,
        data: data,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data is Map<String, dynamic>
            ? response.data
            : {'success': true, 'data': response.data};
      }

      final errorBody = response.data;
      final errorMessage = errorBody is Map
          ? (errorBody['message'] ?? errorBody['error'] ?? errorBody['detail'] ?? errorBody.toString())
          : response.statusMessage;
      throw Exception('Failed to book Aadhaar appointment (${response.statusCode}): $errorMessage');
    } on DioError catch (e) {
      if (e.response != null) {
        final errorBody = e.response?.data;
        final errorMessage = errorBody is Map
            ? (errorBody['message'] ?? errorBody['error'] ?? errorBody['detail'] ?? errorBody.toString())
            : e.response?.statusMessage ?? e.message;
        throw Exception('Failed to book Aadhaar appointment (${e.response?.statusCode}): $errorMessage');
      }
      throw Exception('Failed to book Aadhaar appointment: ${e.message}');
    } catch (e) {
      throw Exception('Failed to book Aadhaar appointment: $e');
    }
  }
}
