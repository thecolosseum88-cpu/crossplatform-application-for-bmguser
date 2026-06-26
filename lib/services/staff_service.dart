import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/staff_model.dart';

class StaffService {
  final ApiClient apiClient;

  StaffService(this.apiClient);

  Future<StaffModel> createStaff(StaffModel staff) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.staff,
      data: staff.toJson(),
    );
    return StaffModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> getAllStaff({
    int page = 1,
    int limit = 10,
    String? department,
    bool? isActive,
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.staff,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (department != null) 'department': department,
        if (isActive != null) 'isActive': isActive,
      },
    );

    final List<dynamic> data = response.data["data"];
    final List<StaffModel> staffList = data.map((e) => StaffModel.fromJson(e)).toList();

    return {
      'staff': staffList,
      'pagination': response.data['pagination'],
    };
  }

  Future<void> assignRolesToStaff(String staffId, List<String> roleIds) async {
    await apiClient.dio.put(
      ApiEndpoints.staffRoles(staffId),
      data: {"roleIds": roleIds},
    );
  }

  Future<Map<String, dynamic>> staffLogin(String email, String password) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.staffLogin,
      data: {
        "email": email,
        "password": password,
      },
    );

    final token = response.data["token"];
    await apiClient.storage.write(key: "token", value: token);

    return {
      "token": token,
      "staff": StaffModel.fromJson(response.data["staff"]),
    };
  }
}
