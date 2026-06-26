import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/user_model.dart';
import '../core/local_storage_service.dart';

class UserService {
  final ApiClient _apiClient = ApiClient();
  final LocalStorageService _localStorage = LocalStorageService();

  /// Fetches the current user's profile
  Future<UserModel?> getMe() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.userMe);
      
      if (response.statusCode == 200) {
        // Backend might return the user object directly or nested in a 'data' key
        final userData = response.data is Map ? (response.data['data'] ?? response.data) : response.data;
        if (userData != null) {
          await _localStorage.setJson("user_profile", userData);
        }
        return UserModel.fromJson(userData);
      }
      return null;
    } catch (e) {
      print('Error fetching user profile: $e');
      // If error, try returning from cache
      final cachedUser = _localStorage.getJson("user_profile");
      if (cachedUser != null) {
        return UserModel.fromJson(cachedUser);
      }
      return null;
    }
  }

  /// Updates the current user's profile
  Future<UserModel?> updateMe(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.put(
        ApiEndpoints.userMe,
        data: data,
      );
      
      if (response.statusCode == 200) {
        final userData = response.data is Map ? (response.data['data'] ?? response.data) : response.data;
        return UserModel.fromJson(userData);
      }
      return null;
    } catch (e) {
      print('Error updating user profile: $e');
      return null;
    }
  }
}
