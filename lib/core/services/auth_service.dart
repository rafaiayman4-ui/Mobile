import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_client.dart';
import '../network/api_response.dart';

class AuthService {
  final _client = ApiClient();
  final _storage = const FlutterSecureStorage();

  Future<ApiResponse> sendOtp(String phoneNumber) async {
    return await _client.post('/auth/send-otp', {'phoneNumber': phoneNumber}, auth: false);
  }

  Future<ApiResponse> verifyOtp(String phoneNumber, String code) async {
    return await _client.post('/auth/verify-otp', {'phoneNumber': phoneNumber, 'code': code}, auth: false);
  }

  Future<ApiResponse> registerClient(Map<String, dynamic> data) async {
    return await _client.post('/auth/register/client', data, auth: false);
  }

  Future<ApiResponse> registerBarber(Map<String, dynamic> data) async {
    return await _client.post('/auth/register/barber', data, auth: false);
  }

  Future<ApiResponse> login(String email, String password) async {
    final res = await _client.post('/auth/login', {'email': email, 'password': password}, auth: false);
    if (res.success && res.data != null && res.data['token'] != null) {
      await _storage.write(key: 'jwt', value: res.data['token']);
      if (res.data['user']['role'] != null) {
        await _storage.write(key: 'userRole', value: res.data['user']['role']);
      }
      if (res.data['user']['shopStatus'] != null) {
        await _storage.write(key: 'shopStatus', value: res.data['user']['shopStatus']);
      }
    }
    return res;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt');
    await _storage.delete(key: 'userRole');
    await _storage.delete(key: 'shopStatus');
  }

  Future<ApiResponse> checkCurrentStatus() async {
    final res = await _client.get('/shops/my-shop');
    if (res.success && res.data != null) {
      final status = res.data['status'];
      if (status != null) {
        await _storage.write(key: 'shopStatus', value: status);
      }
    }
    return res;
  }
}
