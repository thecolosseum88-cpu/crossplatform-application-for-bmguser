import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/ticket_model.dart';

class TicketService {
  final ApiClient apiClient;
  TicketService({ApiClient? apiClient}) : apiClient = apiClient ?? ApiClient();

  // 1. Fetch all issue categories + subcategories (no auth needed)
  Future<List<IssueCategory>> getIssueCategories() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.issueCategories);
      final data = response.data;
      final list = data is List ? data : (data['data'] ?? []);
      return (list as List)
          .map((e) => IssueCategory.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Failed to load categories: ${e.response?.data ?? e.message}');
    }
  }

  // 2. Fetch all tickets for the logged-in user
  Future<List<TicketModel>> getMyTickets() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.myTickets);
      final data = response.data;
      List<dynamic> list;
      if (data is List) {
        list = data;
      } else if (data is Map) {
        list = data['data'] ?? data['tickets'] ?? [];
      } else {
        list = [];
      }
      return list
          .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Failed to load tickets: ${e.response?.data ?? e.message}');
    }
  }

  // 3. Create a new ticket
  // IMPORTANT: categoryId = subcategory._id (not parent category!)
  // description format: "[Title] Description"
  Future<TicketModel> createTicket({
    required String title,
    required String subcategoryId,
    required String description,
    Map<String, double>? userLocation,
  }) async {
    final payload = {
      'categoryId': subcategoryId,
      'description': '[$title] $description',
      if (userLocation != null) 'userLocation': userLocation,
    };

    // Verification: Print a log of the payload before sending it
    print('TICKET CREATION PAYLOAD: $payload');

    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.tickets,
        data: payload,
      );
      final data = response.data;
      // Response can be { message, ticket } or just the ticket object
      final ticketData = data is Map && data['ticket'] != null
          ? data['ticket']
          : data;
      return TicketModel.fromJson(ticketData as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['message'] ?? 'Failed to create ticket')
          : 'Failed to create ticket';
      throw Exception(msg);
    }
  }

  // 4. Get status details for a specific ticket
  Future<TicketStatusDetail> getTicketStatus(String ticketId) async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.ticketStatus(ticketId));
      final data = response.data;
      final source = data is Map && data['data'] != null ? data['data'] : data;
      return TicketStatusDetail.fromJson(source as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception('Failed to get ticket status: ${e.response?.data ?? e.message}');
    }
  }
}
