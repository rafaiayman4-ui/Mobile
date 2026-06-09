import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/shop_model.dart';

class FavoriteService {
  final _client = ApiClient();

  Future<ApiResponse> getFavorites() async {
    final res = await _client.get('/favorites');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => ShopModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<bool> checkFavorite(String shopId) async {
    final res = await _client.get('/favorites/$shopId/check');
    if (res.success && res.data != null) {
      return res.data['isFavorited'] == true;
    }
    return false;
  }

  Future<ApiResponse> add(String shopId) async {
    return await _client.post('/favorites/$shopId', {});
  }

  Future<ApiResponse> remove(String shopId) async {
    return await _client.delete('/favorites/$shopId');
  }
}
