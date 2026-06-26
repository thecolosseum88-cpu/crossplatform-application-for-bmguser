import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/permission_model.dart';

class PermissionService {
  final ApiClient apiClient;

  PermissionService(this.apiClient);

  Future<PermissionModel> createPermission(PermissionModel permission) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.permissions,
      data: permission.toJson(),
    );
    return PermissionModel.fromJson(response.data);
  }

  Future<List<PermissionModel>> getAllPermissions() async {
    final response = await apiClient.dio.get(ApiEndpoints.permissions);
    final List<dynamic> data = response.data["data"];
    return data.map((e) => PermissionModel.fromJson(e)).toList();
  }

  Future<RoleModel> createRole(RoleModel role) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.roles,
      data: role.toJson(),
    );
    return RoleModel.fromJson(response.data);
  }

  Future<List<RoleModel>> getAllRoles() async {
    final response = await apiClient.dio.get(ApiEndpoints.roles);
    final List<dynamic> data = response.data["data"];
    return data.map((e) => RoleModel.fromJson(e)).toList();
  }

  Future<RoleModel> assignPermissionsToRole(String roleId, List<String> permissionIds) async {
    final response = await apiClient.dio.put(
      ApiEndpoints.rolePermissions(roleId),
      data: {"permissionIds": permissionIds},
    );
    return RoleModel.fromJson(response.data["data"]);
  }
}
