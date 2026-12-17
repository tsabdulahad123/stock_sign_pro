import 'dart:io' show Platform;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'constants/app_colors.dart';
import 'controllers/audit_controller.dart';
import 'controllers/auth_controller.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_sync_service.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    try {
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    } catch (_) {}
  }
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }

  final storage = await LocalStorageService().init();
  Get.put<LocalStorageService>(storage, permanent: true);

  Get.put<AuditController>(
    AuditController(
      storage: storage,
      syncService: FirestoreSyncService(),
    ),
    permanent: true,
  );

  final authController = Get.put<AuthController>(
    AuthController(
      authService: FirebaseAuthService(),
      storage: storage,
    ),
    permanent: true,
  );

  runApp(StocksynProApp(initialScreen: authController.initialScreen));
}

class StocksynProApp extends StatelessWidget {
  final Widget initialScreen;

  const StocksynProApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Stocksyn Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.navy,
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: initialScreen,
    );
  }
}
