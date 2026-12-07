import 'dart:async';

import '../models/notification_model.dart';

/// Push-notification contract (Firebase Cloud Messaging).
///
/// Phase 2: `FcmService` calls `Firebase.initializeApp`, requests permission,
/// sends the FCM token to the Laravel API, and maps `FirebaseMessaging.onMessage`
/// into [onMessage]. No Firebase SDK is initialised in Phase 1.
abstract class FirebaseService {
  Future<void> initialize();
  Future<String?> getDeviceToken();
  Stream<AppNotification> get onMessage;
}

class MockFirebaseService implements FirebaseService {
  final _controller = StreamController<AppNotification>.broadcast();

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getDeviceToken() async => 'mock-fcm-token';

  @override
  Stream<AppNotification> get onMessage => _controller.stream;

  /// Lets the mock collection flow simulate an incoming push.
  void simulatePush(AppNotification n) => _controller.add(n);
}
