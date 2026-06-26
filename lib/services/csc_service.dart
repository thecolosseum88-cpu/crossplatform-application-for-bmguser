import '../core/api_client.dart';
import '../core/api_endpoints.dart';

class CscService {
  final ApiClient apiClient;

  CscService(this.apiClient);

  // CSC Store Management
  Future<Map<String, dynamic>> createCscStore(Map<String, dynamic> storeData) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.cscStore,
      data: storeData,
    );
    return response.data;
  }

  Future<List<dynamic>> getCscStores() async {
    final response = await apiClient.dio.get(ApiEndpoints.cscStore);
    return response.data is List ? response.data : response.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getCscStore(String id) async {
    final response = await apiClient.dio.get(ApiEndpoints.cscStoreById(id));
    return response.data is Map ? response.data : response.data['data'];
  }

  Future<Map<String, dynamic>> updateCscStore(String id, Map<String, dynamic> storeData) async {
    final response = await apiClient.dio.put(
      ApiEndpoints.cscStoreById(id),
      data: storeData,
    );
    return response.data;
  }

  Future<void> deleteCscStore(String id) async {
    await apiClient.dio.delete(ApiEndpoints.cscStoreById(id));
  }

  // CSC Service Management
  Future<Map<String, dynamic>> createCscService(Map<String, dynamic> serviceData) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.cscService,
      data: serviceData,
    );
    return response.data;
  }

  Future<List<dynamic>> getCscServices() async {
    final response = await apiClient.dio.get(ApiEndpoints.cscService);
    return response.data is List ? response.data : response.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getCscService(String id) async {
    final response = await apiClient.dio.get(ApiEndpoints.cscServiceById(id));
    return response.data is Map ? response.data : response.data['data'];
  }

  // CSC Slot Management
  Future<Map<String, dynamic>> createCscSlot(Map<String, dynamic> slotData) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.cscSlot,
      data: slotData,
    );
    return response.data;
  }

  Future<List<dynamic>> getCscSlots() async {
    final response = await apiClient.dio.get(ApiEndpoints.cscSlot);
    return response.data is List ? response.data : response.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getCscSlot(String id) async {
    final response = await apiClient.dio.get(ApiEndpoints.cscSlotById(id));
    return response.data is Map ? response.data : response.data['data'];
  }

  // CSC Booking Management
  Future<Map<String, dynamic>> createCscBooking(Map<String, dynamic> bookingData) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.cscBooking,
      data: bookingData,
    );
    return response.data;
  }

  Future<List<dynamic>> getCscBookings() async {
    final response = await apiClient.dio.get(ApiEndpoints.cscBooking);
    return response.data is List ? response.data : response.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getCscBooking(String id) async {
    final response = await apiClient.dio.get(ApiEndpoints.cscBookingById(id));
    return response.data is Map ? response.data : response.data['data'];
  }

  Future<Map<String, dynamic>> updateCscBooking(String id, Map<String, dynamic> bookingData) async {
    final response = await apiClient.dio.put(
      ApiEndpoints.cscBookingById(id),
      data: bookingData,
    );
    return response.data;
  }

  // CSC Blocked Dates Management
  Future<Map<String, dynamic>> blockCscDate(Map<String, dynamic> blockData) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.cscBlocked,
      data: blockData,
    );
    return response.data;
  }

  Future<List<dynamic>> getCscBlockedDates() async {
    final response = await apiClient.dio.get(ApiEndpoints.cscBlocked);
    return response.data is List ? response.data : response.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getCscBlockedDate(String id) async {
    final response = await apiClient.dio.get(ApiEndpoints.cscBlockedById(id));
    return response.data is Map ? response.data : response.data['data'];
  }

  Future<void> unblockCscDate(String id) async {
    await apiClient.dio.delete(ApiEndpoints.cscBlockedById(id));
  }
}