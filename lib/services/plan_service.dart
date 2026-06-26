import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/plan_model.dart';

class PlanService {
  final ApiClient apiClient;

  PlanService(this.apiClient);

  Future<Map<String, dynamic>> getPlans({int page = 1, int limit = 10, bool? isActive}) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.plans,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (isActive != null) 'isActive': isActive,
      },
    );

    final responseData = response.data;
    List<PlanModel> plans = [];
    dynamic pagination;

    if (responseData is List) {
      // Backend returned list directly
      plans = responseData.map((e) => PlanModel.fromJson(e)).toList();
    } else if (responseData is Map) {
      // Backend returned object
      final rawData = responseData["data"] ?? responseData["docs"] ?? [];
      if (rawData is List) {
        plans = rawData.map((e) => PlanModel.fromJson(e)).toList();
      } else if (rawData is Map && rawData["docs"] is List) {
        // Nested pagination structure (mongoose-paginate-v2)
        plans = (rawData["docs"] as List).map((e) => PlanModel.fromJson(e)).toList();
        pagination = rawData;
      }
      pagination ??= responseData['pagination'] ?? responseData['meta'];
    }

    return {
      'plans': plans,
      'pagination': pagination,
    };
  }

  Future<PlanModel> getPlanById(String id) async {
    final response = await apiClient.dio.get(ApiEndpoints.plan(id));
    return PlanModel.fromJson(response.data);
  }

  Future<PlanModel> createPlan(PlanModel plan) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.plans,
      data: plan.toJson(),
    );
    return PlanModel.fromJson(response.data);
  }

  Future<PlanModel> updatePlan(String id, Map<String, dynamic> data) async {
    final response = await apiClient.dio.put(
      ApiEndpoints.plan(id),
      data: data,
    );
    return PlanModel.fromJson(response.data);
  }

  Future<void> deletePlan(String id) async {
    await apiClient.dio.delete(ApiEndpoints.plan(id));
  }
}
