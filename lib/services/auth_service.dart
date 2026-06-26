import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/local_storage_service.dart';
import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/user_model.dart';

class AuthService {
  final ApiClient apiClient;
  final storage = const FlutterSecureStorage();
  final LocalStorageService localStorage = LocalStorageService();

  AuthService(this.apiClient);

  // STEP 1: Send OTP
  String _normalizePhone(String phone) {
    var normalized = phone.trim();
    if (normalized.startsWith('0')) {
      normalized = normalized.substring(1);
    }
    if (!normalized.startsWith('+')) {
      if (normalized.length == 10) {
        normalized = '+91$normalized';
      }
    }
    return normalized;
  }

  Future<bool> sendOtp(String phone, {String? email}) async {
    final normalizedPhone = _normalizePhone(phone);

    final response = await apiClient.dio.post(
      ApiEndpoints.sendOtp,
      data: {
        "phone": normalizedPhone,
        if (email != null) "email": email,
      },
    );

    final data = response.data;

    // Some backend returns otpId, some return otp or message; treat 200/201 as success.
    final String? otpId = data["otpId"]?.toString() ??
        (data["data"] is Map ? data["data"]["otpId"]?.toString() : null) ??
        data["otp"]?.toString();

    if ((response.statusCode == 200 || response.statusCode == 201) && (otpId != null || data["status"] == "success" || data["message"] != null)) {
      return true;
    }

    // If backend uses non-standard response but status is OK, proceed.
    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    }

    // Explicit failure response
    final errorMessage = data["message"] ?? data["error"] ?? "Unable to send OTP";
    throw Exception(errorMessage);
  }

  // STEP 2: Verify OTP
  Future<bool> verifyOtp(String phone, String otp) async {
    final normalizedPhone = _normalizePhone(phone);

    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.verifyOtp,
        data: {
          "phone": normalizedPhone,
          "otp": otp,
        },
      );

      final data = response.data;
      
      // Save token if returned
      final token = data["token"] ?? (data["data"] is Map ? data["data"]["token"] : null);
      if (token != null) {
        await apiClient.storage.write(key: "token", value: token.toString());
      }

      // Save user data if returned
      final userData = data["user"] ?? (data["data"] is Map ? data["data"]["user"] : null);
      if (userData != null) {
        await localStorage.setJson("user_profile", userData);
      }

      // Save session flag so user stays logged in on app reopen
      await localStorage.setBool("is_logged_in", true);

      // If we got a 200/201 without an error, it's likely a success
      // Check for common success indicators
      final bool isExplicitSuccess = (data["verified"] == true) || 
                                     (data["status"] == "success") ||
                                     (data["message"]?.toString().toLowerCase().contains("success") ?? false);
      
      // If none of the above but we have a token, it's definitely a success
      return isExplicitSuccess || token != null || response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // STEP 3: Register User
  Future<UserModel> registerUser(UserModel user, String password) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.register,
      data: {
        ...user.toJson(),
        "password": password,
      },
    );

    return UserModel.fromJson(response.data);
  }

  // STEP 4: Login User
  Future<UserModel> login(String email, String password) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.login,
      data: {
        "email": email,
        "password": password,
      },
    );

    final token = response.data["token"];
    await saveToken(token);

    final user = response.data["user"];
    if (user != null) {
      await localStorage.setJson("user_profile", user);
    }

    return UserModel.fromJson(response.data["user"]);
  }

  // Admin Login
  Future<UserModel> adminLogin(String email, String password) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.adminLogin,
      data: {
        "email": email,
        "password": password,
      },
    );

    final token = response.data["token"];
    await saveToken(token);

    final user = response.data["user"];
    if (user != null) {
      await localStorage.setJson("user_profile", user);
    }

    return UserModel.fromJson(response.data["user"]);
  }

  // Staff Send OTP
  Future<String> sendStaffOtp(String phone) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.staffSendOtp,
      data: {
        "phone": phone,
      },
    );

    final data = response.data;
    final String? otpId = data["otpId"]?.toString() ??
                         (data["data"] is Map ? data["data"]["otpId"]?.toString() : null) ??
                         data["otp"]?.toString();

    if (otpId == null) {
      throw Exception("Neither otpId nor otp found in response: ${response.data}");
    }

    return otpId;
  }

  // Staff Verify OTP
  Future<bool> verifyStaffOtp(String phone, String otp) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.staffVerifyOtp,
        data: {
          "phone": phone,
          "otp": otp,
        },
      );

      final data = response.data;

      // Save token if returned
      final token = data["token"] ?? (data["data"] is Map ? data["data"]["token"] : null);
      if (token != null) {
        await apiClient.storage.write(key: "token", value: token.toString());
      }

      // Save user data if returned
      final userData = data["user"] ?? (data["data"] is Map ? data["data"]["user"] : null);
      if (userData != null) {
        await localStorage.setJson("user_profile", userData);
      }

      return token != null || response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // Save token
  Future<void> saveToken(String token) async {
    await storage.write(key: "token", value: token);
  }

  // Logout
  Future<void> logout() async {
    await storage.delete(key: "token");
    await localStorage.remove("user_profile");
    // Clear session flag so user must login again
    await localStorage.setBool("is_logged_in", false);
  }
}
