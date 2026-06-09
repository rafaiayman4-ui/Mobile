import 'package:firebase_messaging/firebase_messaging.dart';
import '../network/api_client.dart';
import 'dart:io';

class DeviceService {
  final _client = ApiClient();

  Future<void> syncToken() async {
    try {
      final fcm = FirebaseMessaging.instance;
      final settings = await fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        final token = await fcm.getToken();
        if (token != null) {
          await _client.post('/devices/token', {
            'fcmToken': token,
            'deviceType': Platform.isAndroid ? 'ANDROID' : 'IOS',
          });
          print('FCM Token synced: $token');
        }
      }
    } catch (e) {
      print('Error syncing FCM token: $e');
    }
  }

  static Future<void> handleBackgroundMessage(RemoteMessage message) async {
    print('Handling background message: ${message.messageId}');
  }
}
