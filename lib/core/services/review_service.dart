import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/review_model.dart';

class ReviewService {
  final _client = ApiClient();

  Future<ApiResponse> getShopReviews(String shopId) async {
    final res = await _client.get('/reviews/shop/$shopId', auth: false);
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => ReviewModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> createReview(String appointmentId, int rating, String? comment) async {
    return await _client.post('/reviews', {
      'appointmentId': appointmentId,
      'rating': rating,
      'comment': comment,
    });
  }
}
