import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/staff_model.dart';

class TeamService {
  final _client = ApiClient();

  Future<ApiResponse> getTeam() async {
    final res = await _client.get('/team');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => StaffModel.fromJson(e)).toList();
      return ApiResponse(
        success: true,
        statusCode: res.statusCode,
        message: res.message,
        data: list,
      );
    }
    return res;
  }

  Future<ApiResponse> addStaff(String name, String role) async {
    return await _client.post('/team', {
      'name': name,
      'role': role,
    });
  }

  Future<ApiResponse> removeStaff(String staffId) async {
    return await _client.delete('/team/$staffId');
  }
}
