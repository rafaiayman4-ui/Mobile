import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/appointment_model.dart';

class AppointmentService {
  final _client = ApiClient();

  Future<ApiResponse> reserve(String shopId, String serviceId, String date, String startTime) async {
    return await _client.post('/appointments/reserve', {
      'shopId': shopId,
      'serviceId': serviceId,
      'date': date,
      'startTime': startTime,
    });
  }

  Future<ApiResponse> book(String shopId, String serviceId, String date, String startTime, {String? lockId}) async {
    return await _client.post('/appointments', {
      'shopId': shopId,
      'serviceId': serviceId,
      'date': date,
      'startTime': startTime,
      'lockId': lockId,
    });
  }

  Future<ApiResponse> getMyBookings() async {
    final res = await _client.get('/appointments/my');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => AppointmentModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> getShopBookings(String date) async {
    final res = await _client.get('/appointments/shop?date=$date');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => AppointmentModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> getById(String id) async {
    final res = await _client.get('/appointments/$id');
    if (res.success && res.data != null) {
      return ApiResponse(success: true, statusCode: res.statusCode, data: AppointmentModel.fromJson(res.data), message: res.message);
    }
    return res;
  }

  Future<ApiResponse> cancel(String id) async {
    return await _client.put('/appointments/$id/cancel', {});
  }

  Future<ApiResponse> complete(String id) async {
    return await _client.put('/appointments/$id/complete', {});
  }
}
