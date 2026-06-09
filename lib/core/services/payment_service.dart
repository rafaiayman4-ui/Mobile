import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../network/api_client.dart';

class PaymentService {
  final _client = ApiClient();

  static Future<void> init(String publishableKey) async {
    Stripe.publishableKey = publishableKey;
    await Stripe.instance.applySettings();
  }

  Future<bool> processPayment(double amount) async {
    try {
      // 1. Create PaymentIntent on backend
      final response = await _client.post('/payments/intent', {
        'amount': amount,
        'currency': 'eur',
      });

      if (!response.success) {
        // If server says payments are not configured (503), we skip payment and allow booking
        if (response.statusCode == 503) {
          debugPrint('Payments disabled on server, skipping payment step.');
          return true;
        }
        throw Exception(response.message);
      }

      final clientSecret = response.data['clientSecret'];

      // 2. Initialize Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'TaperHQ',
          style: ThemeMode.light,
        ),
      );

      // 3. Present Payment Sheet
      await Stripe.instance.presentPaymentSheet();

      return true;
    } catch (e) {
      if (e is StripeException) {
        print('Stripe Error: ${e.error.localizedMessage}');
      } else {
        print('General Payment Error: $e');
      }
      return false;
    }
  }
}
