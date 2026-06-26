import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/user_model.dart';

class AdminService {
  final ApiClient apiClient;

  AdminService(this.apiClient);

  Future<UserModel> getAdminProfile(String adminId) async {
    final response = await apiClient.dio.get(ApiEndpoints.adminProfile(adminId));
    return UserModel.fromJson(response.data);
  }

  Future<UserModel> updateAdminProfile(String adminId, Map<String, dynamic> data) async {
    final response = await apiClient.dio.put(
      ApiEndpoints.adminProfile(adminId),
      data: data,
    );
    return UserModel.fromJson(response.data);
  }

  Future<void> changeAdminPassword(String adminId, String currentPassword, String newPassword, String confirmPassword) async {
    await apiClient.dio.put(
      ApiEndpoints.adminChangePassword(adminId),
      data: {
        "currentPassword": currentPassword,
        "newPassword": newPassword,
        "confirmPassword": confirmPassword,
      },
    );
  }
}
