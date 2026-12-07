import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/notification_model.dart';
import '../models/reward_model.dart';
import '../services/api_service.dart';
import 'notification_controller.dart';

class InsufficientPointsException implements Exception {
  @override
  String toString() => 'You do not have enough points for this reward.';
}

class RewardController extends ChangeNotifier {
  RewardController(this._api, this._notifications);

  final ApiService _api;
  final NotificationController _notifications;

  List<Reward> _rewards = [];
  final List<PointsTransaction> _ledger = [];
  bool _busy = false;

  List<Reward> get rewards => _rewards;
  bool get isBusy => _busy;

  Future<void> load() async {
    _rewards = await _api.getRewards();
    _ledger
      ..clear()
      ..addAll(await _api.getLedger());
    notifyListeners();
  }

  Reward? byId(String id) {
    for (final r in _rewards) {
      if (r.id == id) return r;
    }
    return null;
  }

  PointsTransaction? txById(String id) {
    for (final t in _ledger) {
      if (t.id == id) return t;
    }
    return null;
  }

  Reward? byName(String name) {
    for (final r in _rewards) {
      if (r.name == name) return r;
    }
    return null;
  }

  List<PointsTransaction> ledgerFor(String userId) =>
      _ledger.where((t) => t.userId == userId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  int earned(String userId) => _sum(userId, PointsTxType.earned);
  int redeemed(String userId) => _sum(userId, PointsTxType.redeemed);
  int balance(String userId) => earned(userId) - redeemed(userId);

  int _sum(String userId, PointsTxType type) => _ledger
      .where((t) => t.userId == userId && t.type == type)
      .fold(0, (s, t) => s + t.points);

  Future<void> credit({
    required String userId,
    required int points,
    required String requestId,
  }) async {
    final tx = await _api.addLedgerEntry(PointsTransaction(
      id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      type: PointsTxType.earned,
      points: points,
      description: 'Collection $requestId completed',
      date: DateTime.now(),
      reference: requestId,
    ));
    _ledger.add(tx);
    _notifications.push(
      userId: userId,
      title: 'Reward points credited',
      message: '$points points from collection $requestId are now available.',
      type: NotificationType.pointsCredited,
      requestId: requestId,
    );
    notifyListeners();
  }

  /// Deducts points and returns the transaction carrying the voucher code.
  Future<PointsTransaction> redeem(String userId, Reward reward) async {
    if (balance(userId) < reward.pointsRequired) {
      throw InsufficientPointsException();
    }
    _busy = true;
    notifyListeners();
    try {
      final tx = await _api.addLedgerEntry(PointsTransaction(
        id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
        userId: userId,
        type: PointsTxType.redeemed,
        points: reward.pointsRequired,
        description: reward.name,
        date: DateTime.now(),
        reference: _voucherCode(),
      ));
      _ledger.add(tx);
      _notifications.push(
        userId: userId,
        title: 'Redemption successful',
        message: 'Your ${reward.name} code is ${tx.reference}.',
        type: NotificationType.redemption,
      );
      return tx;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  String _voucherCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    return 'ECO-${List.generate(4, (_) => chars[r.nextInt(chars.length)]).join()}';
  }
}
