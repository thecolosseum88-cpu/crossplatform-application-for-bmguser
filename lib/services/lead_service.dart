import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/lead_model.dart';

class LeadService {
  final ApiClient apiClient;

  LeadService(this.apiClient);

  Future<LeadModel> createLead(LeadModel lead) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.leads,
      data: lead.toJson(),
    );
    return LeadModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> getLeads({
    int page = 1,
    int limit = 10,
    String? status,
    String? city,
    String? phone,
    String? userId,
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.leads,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (city != null) 'city': city,
        if (phone != null) 'phone': phone,
        if (userId != null) 'userId': userId,
      },
    );

    // Backend might return the list directly or nested in a 'data' key
    final dynamic responseData = response.data;
    if (responseData is Map && responseData['success'] == false) {
      throw Exception(responseData['message'] ?? 'API Error');
    }

    List<dynamic> dataList = [];
    
    if (responseData is Map) {
      if (responseData['data'] is List) {
        dataList = responseData['data'];
      } else if (responseData['leads'] is List) {
        dataList = responseData['leads'];
      }
    } else if (responseData is List) {
      dataList = responseData;
    }

    final List<LeadModel> leads = [];
    for (var e in dataList) {
      try {
        leads.add(LeadModel.fromJson(e));
      } catch (err) {
        print('Error parsing lead: $err');
      }
    }

    return {
      'leads': leads,
      'pagination': responseData is Map ? responseData['pagination'] : null,
    };
  }

  Future<Map<String, dynamic>> getMyLeads({
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.myLeads,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
      },
    );

    final dynamic responseData = response.data;
    if (responseData is Map && responseData['success'] == false) {
      throw Exception(responseData['message'] ?? 'API Error');
    }

    List<dynamic> dataList = [];
    
    if (responseData is Map) {
      if (responseData['data'] is List) {
        dataList = responseData['data'];
      } else if (responseData['leads'] is List) {
        dataList = responseData['leads'];
      }
    } else if (responseData is List) {
      dataList = responseData;
    }

    final List<LeadModel> leads = [];
    for (var e in dataList) {
      try {
        leads.add(LeadModel.fromJson(e));
      } catch (err) {
        print('Error parsing lead: $err');
      }
    }

    return {
      'leads': leads,
      'pagination': responseData is Map ? responseData['pagination'] : null,
    };
  }

  Future<LeadModel> getLeadById(String id) async {
    final response = await apiClient.dio.get(ApiEndpoints.lead(id));
    return LeadModel.fromJson(response.data);
  }

  Future<LeadModel> updateLeadStatus(String id, String status) async {
    final response = await apiClient.dio.patch(
      ApiEndpoints.leadStatus(id),
      data: {"status": status},
    );
    return LeadModel.fromJson(response.data["data"]);
  }

  Future<void> deleteLead(String id) async {
    await apiClient.dio.delete(ApiEndpoints.lead(id));
  }

  Future<LeadModel> activateLead(String id) async {
    final response = await apiClient.dio.patch(ApiEndpoints.leadActivate(id));
    return LeadModel.fromJson(response.data["data"]);
  }
}
