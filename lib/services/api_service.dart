import '../data/mock_data.dart';
import '../models/notification_model.dart';
import '../models/pickup_request_model.dart';
import '../models/recycling_category_model.dart';
import '../models/recycling_centre_model.dart';
import '../models/reward_model.dart';
import '../models/user_model.dart';

/// Contract for the in-house Laravel REST API (backed by MySQL).
///
/// Phase 2: `LaravelApiService` implements this over HTTP, e.g.
///   GET  /api/categories            → getCategories
///   GET  /api/centres               → getCentres
///   GET  /api/pickups?member_id=    → getPickups
///   POST /api/pickups               → createPickup
///   PATCH /api/pickups/{id}         → updatePickup
///   GET  /api/rewards               → getRewards
///   POST /api/rewards/{id}/redeem   → redeemReward
/// Firebase, Google Maps and S3 calls are made by the app directly — this
/// API never proxies them.
abstract class ApiService {
  Future<List<RecyclingCategory>> getCategories();
  Future<List<RecyclingCentre>> getCentres();
  Future<List<PickupRequest>> getPickups();
  Future<PickupRequest> createPickup(PickupRequest request);
  Future<PickupRequest> updatePickup(PickupRequest request);
  Future<List<Reward>> getRewards();
  Future<List<PointsTransaction>> getLedger();
  Future<PointsTransaction> addLedgerEntry(PointsTransaction tx);
  Future<List<AppNotification>> getNotifications();
  Future<UserModel> updateProfile(UserModel user);
}

/// In-memory implementation. State lives for the lifetime of the app so a
/// booking made as a member is visible after logging in as the operator.
class MockApiService implements ApiService {
  final List<PickupRequest> _pickups = MockData.pickups;
  final List<PointsTransaction> _ledger = MockData.ledger;

  static const _latency = Duration(milliseconds: 350);

  @override
  Future<List<RecyclingCategory>> getCategories() async {
    await Future.delayed(_latency);
    return MockData.categories;
  }

  @override
  Future<List<RecyclingCentre>> getCentres() async {
    await Future.delayed(_latency);
    return MockData.centres;
  }

  @override
  Future<List<PickupRequest>> getPickups() async {
    await Future.delayed(_latency);
    return List.of(_pickups);
  }

  @override
  Future<PickupRequest> createPickup(PickupRequest request) async {
    await Future.delayed(const Duration(milliseconds: 900));
    _pickups.insert(0, request);
    return request;
  }

  @override
  Future<PickupRequest> updatePickup(PickupRequest request) async {
    await Future.delayed(_latency);
    final i = _pickups.indexWhere((p) => p.id == request.id);
    if (i >= 0) _pickups[i] = request;
    return request;
  }

  @override
  Future<List<Reward>> getRewards() async {
    await Future.delayed(_latency);
    return MockData.rewards;
  }

  @override
  Future<List<PointsTransaction>> getLedger() async {
    await Future.delayed(_latency);
    return List.of(_ledger);
  }

  @override
  Future<PointsTransaction> addLedgerEntry(PointsTransaction tx) async {
    await Future.delayed(_latency);
    _ledger.add(tx);
    return tx;
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    await Future.delayed(_latency);
    return MockData.notifications;
  }

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    await Future.delayed(_latency);
    return user;
  }
}
