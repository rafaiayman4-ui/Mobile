import '../network/api_client.dart';
import '../network/api_response.dart';

class TimeSlot {
  final String time;
  final bool taken;
  const TimeSlot(this.time, {this.taken = false});
}

class AvailabilityService {
  final _client = ApiClient();

  Future<ApiResponse> getSlots(String shopId, String date, String serviceId) async {
    final res = await _client.get('/availability/$shopId?date=$date&serviceId=$serviceId');
    if (res.success && res.data is Map) {
      final available = List<String>.from(res.data['slots'] ?? const []);
      final taken = List<String>.from(res.data['taken'] ?? const []);

      final merged = <TimeSlot>[
        ...available.map((t) => TimeSlot(t, taken: false)),
        ...taken.map((t) => TimeSlot(t, taken: true)),
      ]..sort((a, b) => a.time.compareTo(b.time));

      return ApiResponse(
        success: true,
        statusCode: res.statusCode,
        data: merged,
        message: res.message,
      );
    }
    return res;
  }
}
