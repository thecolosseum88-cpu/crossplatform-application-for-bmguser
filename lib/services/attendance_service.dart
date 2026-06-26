import '../core/api_client.dart';
import '../core/api_endpoints.dart';

class AttendanceService {
  final ApiClient apiClient;

  AttendanceService(this.apiClient);

  // Check In
  Future<Map<String, dynamic>> checkIn({
    required double latitude,
    required double longitude,
    String? notes,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.attendanceCheckIn,
      data: {
        "location": {
          "lat": latitude,
          "lng": longitude,
        },
        if (notes != null) "notes": notes,
      },
    );
    return response.data is Map ? response.data : response.data['data'];
  }

  // Check Out
  Future<Map<String, dynamic>> checkOut({
    required double latitude,
    required double longitude,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.attendanceCheckOut,
      data: {
        "location": {
          "lat": latitude,
          "lng": longitude,
        },
      },
    );
    return response.data is Map ? response.data : response.data['data'];
  }

  // Get My Attendance Records
  Future<List<dynamic>> getMyAttendance() async {
    final response = await apiClient.dio.get(ApiEndpoints.attendanceMy);
    return response.data is List ? response.data : response.data['data'] ?? [];
  }

  // Get Attendance by Date Range (if API supports it)
  Future<List<dynamic>> getAttendanceByDateRange({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final queryParams = <String, dynamic>{};
    if (startDate != null) {
      queryParams['startDate'] = startDate.toIso8601String().split('T')[0];
    }
    if (endDate != null) {
      queryParams['endDate'] = endDate.toIso8601String().split('T')[0];
    }

    final response = await apiClient.dio.get(
      ApiEndpoints.attendanceMy,
      queryParameters: queryParams,
    );
    return response.data is List ? response.data : response.data['data'] ?? [];
  }
}