import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/job_model.dart';

class JobService {
  final ApiClient apiClient;

  JobService(this.apiClient);

  Future<JobModel> assignTechnician(String leadId, String technicianId, DateTime scheduledDate, String timeSlot) async {
    final response = await apiClient.dio.put(
      ApiEndpoints.assignTechnician(leadId),
      data: {
        "technicianId": technicianId,
        "scheduledDate": scheduledDate.toIso8601String(),
        "timeSlot": timeSlot,
      },
    );
    return JobModel.fromJson(response.data["data"]);
  }

  Future<List<JobModel>> getMyJobs({String? status, int page = 1}) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.myJobs,
      queryParameters: {
        if (status != null) "status": status,
        "page": page,
      },
    );

    final List<dynamic> data = response.data["data"];
    return data.map((e) => JobModel.fromJson(e)).toList();
  }

  Future<JobModel> updateJobStatus(String id, String status, {String? notes}) async {
    final response = await apiClient.dio.put(
      ApiEndpoints.jobStatus(id),
      data: {
        "status": status,
        if (notes != null) "notes": notes,
      },
    );
    return JobModel.fromJson(response.data["data"]);
  }
}
