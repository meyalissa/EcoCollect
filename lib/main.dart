import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_controller.dart';
import 'providers/collection_controller.dart';
import 'providers/notification_controller.dart';
import 'providers/reward_controller.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/aws_storage_service.dart';
import 'services/firebase_service.dart';
import 'services/maps_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Request Poppins up front and wait briefly so the first layout uses the
  // real font metrics (otherwise chips are sized with the fallback font).
  AppTheme.light;
  try {
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 4));
  } catch (_) {
    // Offline or slow network: continue with the fallback font.
  }
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Phase 1 wiring: mock services. Phase 2 swaps each line for the real
  // implementation (FirebaseAuthService, LaravelApiService, FcmService,
  // GoogleMapsService, S3StorageService) without touching any screen.
  final AuthService auth = MockAuthService();
  final ApiService api = MockApiService();
  final FirebaseService push = MockFirebaseService();
  final MapsService maps = MockMapsService();
  final AwsStorageService storage = MockAwsStorageService();

  final authController = AuthController(auth, api);
  final notifications = NotificationController(api, push)..load();
  final rewards = RewardController(api, notifications)..load();
  final collections =
      CollectionController(api, storage, maps, rewards, notifications)..load();

  runApp(EcoCollectApp(
    auth: authController,
    notifications: notifications,
    rewards: rewards,
    collections: collections,
    maps: maps,
  ));
}

class EcoCollectApp extends StatefulWidget {
  final AuthController auth;
  final NotificationController notifications;
  final RewardController rewards;
  final CollectionController collections;
  final MapsService maps;

  const EcoCollectApp({
    super.key,
    required this.auth,
    required this.notifications,
    required this.rewards,
    required this.collections,
    required this.maps,
  });

  @override
  State<EcoCollectApp> createState() => _EcoCollectAppState();
}

class _EcoCollectAppState extends State<EcoCollectApp> {
  late final GoRouter _router = buildRouter(widget.auth);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MapsService>.value(value: widget.maps),
        ChangeNotifierProvider.value(value: widget.auth),
        ChangeNotifierProvider.value(value: widget.notifications),
        ChangeNotifierProvider.value(value: widget.rewards),
        ChangeNotifierProvider.value(value: widget.collections),
      ],
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
