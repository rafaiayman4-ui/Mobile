import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/dashboard_stats_model.dart';

class DashboardService {
  final _client = ApiClient();

  Future<ApiResponse> getStats() async {
    final res = await _client.get('/dashboard');
    if (res.success && res.data != null) {
      return ApiResponse(success: true, statusCode: res.statusCode, data: DashboardStatsModel.fromJson(res.data), message: res.message);
    }
    return res;
  }
}
