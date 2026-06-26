import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/connection_model.dart';

class ConnectionService {
  final ApiClient apiClient;
  ConnectionService(this.apiClient);

  /// Fetch a single connection by its ID.
  Future<ConnectionModel> getConnection(String connectionId) async {
    final response = await apiClient.dio.get(ApiEndpoints.connection(connectionId));
    final data = response.data;
    if (data is Map && data['data'] != null) {
      return ConnectionModel.fromJson(Map<String, dynamic>.from(data['data']));
    }
    return ConnectionModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// Fetch connections for a user.
  ///
  /// Strategy:
  ///  1. If [connectionId] is provided, call GET /connections/:id directly.
  ///  2. Otherwise call GET /connections?userId=[userId] (list endpoint).
  Future<List<ConnectionModel>> getConnectionsForUser({
    String? connectionId,
    String? userId,
  }) async {
    // We strictly use the endpoint provided by the user: GET /connections/my-connections
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.myConnections,
      );

      final data = response.data;
      print('DEBUG: Connections API response: $data');
      List<dynamic> list = [];
      
      if (data is Map) {
        // Handle various possible keys for the list
        list = (data['data'] ?? 
                data['connections'] ?? 
                data['allConnections'] ?? 
                data['connection'] ?? 
                []) as List<dynamic>;
      } else if (data is List) {
        list = data;
      }

      final result = <ConnectionModel>[];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          try {
            result.add(ConnectionModel.fromJson(item));
          } catch (e) {
            print('Error parsing connection item: $e');
          }
        }
      }
      return result;
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        print('404 Error: The endpoint ${ApiEndpoints.myConnections} was not found.');
        return [];
      }
      rethrow;
    }
  }
}
