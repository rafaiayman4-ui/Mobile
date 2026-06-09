import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/api_response.dart';
import '../models/shop_model.dart';

class ShopImage {
  final String id;
  final String url;
  final int position;
  final bool isCover;
  ShopImage({required this.id, required this.url, required this.position, required this.isCover});

  factory ShopImage.fromJson(Map<String, dynamic> j) => ShopImage(
        id: j['id'] as String,
        url: j['url'] as String,
        position: (j['position'] as num?)?.toInt() ?? 0,
        isCover: (j['is_cover'] == true || j['is_cover'] == 1),
      );
}

class ShopService {
  final _client = ApiClient();
  final _storage = const FlutterSecureStorage();

  Future<ApiResponse> getShops({String? city, String? query}) async {
    final queryParams = [];
    if (city != null) queryParams.add('city=$city');
    if (query != null) queryParams.add('query=$query');
    
    final qString = queryParams.isNotEmpty ? '?${queryParams.join('&')}' : '';
    
    final res = await _client.get('/shops$qString');
    if (res.success && res.data != null) {
      final list = (res.data as List).map((e) => ShopModel.fromJson(e)).toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> getShopById(String shopId) async {
    final res = await _client.get('/shops/$shopId');
    if (res.success && res.data != null) {
      return ApiResponse(success: true, statusCode: res.statusCode, data: ShopModel.fromJson(res.data), message: res.message);
    }
    return res;
  }

  Future<ApiResponse> getMyShop() async {
    final res = await _client.get('/shops/my-shop');
    if (res.success && res.data != null) {
      return ApiResponse(success: true, statusCode: res.statusCode, data: ShopModel.fromJson(res.data), message: res.message);
    }
    return res;
  }

  Future<ApiResponse> updateMyShop(Map<String, dynamic> data) async {
    return await _client.put('/shops/my-shop', data);
  }

  Future<ApiResponse> toggleStatus(bool isOpen) async {
    return await _client.post('/shops/my-shop/toggle-status', {'isOpen': isOpen});
  }

  Future<ApiResponse> listMyShopImages() async {
    final res = await _client.get('/shops/my-shop/images');
    if (res.success && res.data is List) {
      final list = (res.data as List)
          .map((e) => ShopImage.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse(success: true, statusCode: res.statusCode, data: list, message: res.message);
    }
    return res;
  }

  Future<ApiResponse> uploadShopImages(List<File> files) async {
    if (files.isEmpty) {
      return ApiResponse(success: false, message: 'No files', statusCode: 0);
    }
    try {
      final token = await _storage.read(key: 'jwt');
      final uri = Uri.parse('${AppConfig.baseUrl}/shops/my-shop/images');
      final req = http.MultipartRequest('POST', uri);
      if (token != null) req.headers['Authorization'] = 'Bearer $token';

      for (final f in files) {
        final ext = p.extension(f.path).toLowerCase().replaceFirst('.', '');
        final mime = _extToMime(ext);
        req.files.add(await http.MultipartFile.fromPath(
          'images',
          f.path,
          contentType: MediaType.parse(mime),
          filename: p.basename(f.path).isEmpty ? 'photo.$ext' : p.basename(f.path),
        ));
      }

      final streamed = await req.send().timeout(const Duration(seconds: 60));
      final res = await http.Response.fromStream(streamed);
      final isOk = res.statusCode >= 200 && res.statusCode < 300;

      String? serverMessage;
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          serverMessage = decoded['message'] as String?;
        }
      } catch (_) {}

      return ApiResponse(
        success: isOk,
        statusCode: res.statusCode,
        message: serverMessage ?? (isOk ? 'Images uploaded' : 'Upload failed (${res.statusCode})'),
        data: res.body,
      );
    } on SocketException {
      return ApiResponse(success: false, message: 'Connection failed.', statusCode: 0);
    } on TimeoutException {
      return ApiResponse(success: false, message: 'Upload timeout.', statusCode: 0);
    } catch (e) {
      return ApiResponse(success: false, message: 'Upload error', statusCode: 0);
    }
  }

  Future<ApiResponse> deleteShopImage(String imageId) async {
    return await _client.delete('/shops/my-shop/images/$imageId');
  }

  String _extToMime(String ext) {
    switch (ext) {
      case 'jpg':
      case 'jpeg': return 'image/jpeg';
      case 'png': return 'image/png';
      case 'webp': return 'image/webp';
      case 'gif': return 'image/gif';
      case 'heic': return 'image/heic';
      case 'heif': return 'image/heif';
      default: return 'image/jpeg';
    }
  }

  static String resolveImageUrl(String url) {
    if (url.startsWith('http')) return url;
    final base = AppConfig.baseUrl.replaceAll(RegExp(r'/api/?$'), '');
    return '$base$url';
  }
}
