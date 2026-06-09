import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/user_model.dart';

class UserService {
  final _client = ApiClient();

  Future<ApiResponse> getMe() async {
    final res = await _client.get('/users/me');
    if (res.success && res.data != null) {
      return ApiResponse(
        success: true,
        statusCode: res.statusCode,
        message: res.message,
        data: UserModel.fromJson(res.data),
      );
    }
    return res;
  }

  Future<ApiResponse> updateMe(Map<String, dynamic> data) async {
    return await _client.put('/users/me', data);
  }

  Future<ApiResponse> updateSettings(Map<String, dynamic> settings) async {
    return await _client.patch('/users/settings', settings);
  }
}
