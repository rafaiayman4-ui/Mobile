import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme.dart';
import 'core/config/app_config.dart';
import 'router.dart';
import 'core/services/payment_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppConfig.init();
  await initializeDateFormatting('en_US', null);

  try {
    await PaymentService.init('pk_test_...your_publishable_key...');
  } catch (e) {
    debugPrint('Stripe init failed (non-fatal): $e');
  }

  runApp(const TaperHQApp());
}

class TaperHQApp extends StatelessWidget {
  const TaperHQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SalonTime',
      debugShowCheckedModeBanner: false,
      theme: ShadcnTheme.lightTheme,
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
      ],
    );
  }
}

