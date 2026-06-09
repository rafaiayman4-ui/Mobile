import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/shop_model.dart';
import '../models/user_model.dart';

class AdminService {
  final _client = ApiClient();

  Future<ApiResponse> getPendingShops() async {
    final res = await _client.get('/admin/shops/pending');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => ShopModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> getAllShops({String? status}) async {
    final qString = status != null ? '?status=$status' : '';
    final res = await _client.get('/admin/shops$qString');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => ShopModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> approveShop(String id) async {
    return await _client.put('/admin/shops/$id/approve', {});
  }

  Future<ApiResponse> rejectShop(String id) async {
    return await _client.put('/admin/shops/$id/reject', {});
  }

  Future<ApiResponse> getUsers() async {
    final res = await _client.get('/admin/users');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => UserModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> deactivateUser(String id) async {
    return await _client.delete('/admin/users/$id');
  }
}
