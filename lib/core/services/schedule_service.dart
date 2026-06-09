import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/operating_hours_model.dart';

class ScheduleService {
  final _client = ApiClient();

  Future<ApiResponse> getHours() async {
    final res = await _client.get('/schedule');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => OperatingHoursModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> updateHours(List<Map<String, dynamic>> schedule) async {
    return await _client.put('/schedule', {'schedule': schedule});
  }

  Future<ApiResponse> getCalendar(String from, String to) async {
    // Reuses AppointmentModel usually
    return await _client.get('/schedule/calendar?from=$from&to=$to');
  }
}
