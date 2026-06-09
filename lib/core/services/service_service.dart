import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/service_model.dart';

class ServiceService {
  final _client = ApiClient();

  Future<ApiResponse> getMyServices() async {
    final res = await _client.get('/services/my-shop');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => ServiceModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> createService(Map<String, dynamic> data) async {
    return await _client.post('/services', data);
  }

  Future<ApiResponse> updateService(String id, Map<String, dynamic> data) async {
    return await _client.put('/services/$id', data);
  }

  Future<ApiResponse> deleteService(String id) async {
    return await _client.delete('/services/$id');
  }
}
