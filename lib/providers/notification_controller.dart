import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/notification_model.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';

class NotificationController extends ChangeNotifier {
  NotificationController(this._api, this._push) {
    _sub = _push.onMessage.listen((n) {
      _items.insert(0, n);
      notifyListeners();
    });
  }

  final ApiService _api;
  final FirebaseService _push;
  late final StreamSubscription<AppNotification> _sub;

  final List<AppNotification> _items = [];
  int _seq = 0;

  Future<void> load() async {
    await _push.initialize();
    _items
      ..clear()
      ..addAll(await _api.getNotifications());
    notifyListeners();
  }

  List<AppNotification> forUser(String userId) =>
      _items.where((n) => n.userId == userId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int unreadCount(String userId) =>
      _items.where((n) => n.userId == userId && !n.isRead).length;

  void markRead(String id) {
    final i = _items.indexWhere((n) => n.id == id);
    if (i < 0 || _items[i].isRead) return;
    _items[i] = _items[i].markRead();
    notifyListeners();
  }

  void markAllRead(String userId) {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].userId == userId) _items[i] = _items[i].markRead();
    }
    notifyListeners();
  }

  /// Adds a notification. In Phase 2 these arrive from FCM instead.
  void push({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? requestId,
  }) {
    _items.insert(
      0,
      AppNotification(
        id: 'local-${_seq++}',
        userId: userId,
        title: title,
        message: message,
        type: type,
        createdAt: DateTime.now(),
        requestId: requestId,
      ),
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
