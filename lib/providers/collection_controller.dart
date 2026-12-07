import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';
import '../models/notification_model.dart';
import '../models/pickup_request_model.dart';
import '../models/recycling_category_model.dart';
import '../models/recycling_centre_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/aws_storage_service.dart';
import '../services/maps_service.dart';
import 'notification_controller.dart';
import 'reward_controller.dart';

class MemberStats {
  final double totalKg;
  final int totalRequests;
  final int completed;
  final int active;
  final double co2Kg;
  final double treesSaved;
  final double energyKwh;

  const MemberStats({
    required this.totalKg,
    required this.totalRequests,
    required this.completed,
    required this.active,
    required this.co2Kg,
    required this.treesSaved,
    required this.energyKwh,
  });
}

/// Owns categories, centres and pickup requests, and drives the
/// Pending → Completed status flow.
class CollectionController extends ChangeNotifier {
  CollectionController(
    this._api,
    this._storage,
    this._maps,
    this._rewards,
    this._notifications,
  );

  final ApiService _api;
  final AwsStorageService _storage;
  final MapsService _maps;
  final RewardController _rewards;
  final NotificationController _notifications;

  List<RecyclingCategory> _categories = [];
  List<RecyclingCentre> _centres = [];
  List<PickupRequest> _pickups = [];
  bool _loading = true;
  bool _busy = false;
  int _nextId = 1025;

  List<RecyclingCategory> get categories => _categories;
  List<RecyclingCentre> get centres => _centres;
  bool get isLoading => _loading;
  bool get isBusy => _busy;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    final results = await Future.wait([
      _api.getCategories(),
      _api.getCentres(),
      _api.getPickups(),
      _maps.getCurrentLocation(),
    ]);
    _categories = results[0] as List<RecyclingCategory>;
    final here = results[3] as LatLngPoint;
    _centres = (results[1] as List<RecyclingCentre>)
        .map((c) => c.withDistance(
              _maps.distanceKm(here, LatLngPoint(c.latitude, c.longitude)),
            ))
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    _pickups = results[2] as List<PickupRequest>;
    _loading = false;
    notifyListeners();
  }

  // ------------------------------------------------------------- lookups
  RecyclingCategory category(String id) =>
      _categories.firstWhere((c) => c.id == id,
          orElse: () => MockData.categories.firstWhere((c) => c.id == id));

  RecyclingCentre? centre(String id) {
    for (final c in _centres) {
      if (c.id == id) return c;
    }
    return null;
  }

  PickupRequest? byId(String id) {
    for (final p in _pickups) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<PickupRequest> forMember(String memberId) =>
      _pickups.where((p) => p.memberId == memberId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<PickupRequest> forOperator(String operatorId) =>
      _pickups.where((p) => p.operatorId == operatorId).toList()
        ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

  String categoryNames(PickupRequest p) =>
      p.categoryIds.map((id) => category(id).name).join(', ');

  int estimatePoints(List<PickupItem> items, {double? actualKg}) {
    final est = items.fold<double>(0, (s, i) => s + i.estimatedKg);
    if (est == 0) return 0;
    final factor = (actualKg ?? est) / est;
    return items
        .fold<double>(
          0,
          (s, i) => s + i.estimatedKg * factor * category(i.categoryId).pointsPerKg,
        )
        .round();
  }

  MemberStats statsFor(String memberId) {
    final mine = forMember(memberId);
    final done = mine.where((p) => p.status == PickupStatus.completed);
    double kg = 0, co2 = 0, fibre = 0;
    for (final p in done) {
      final factor = p.effectiveKg / (p.estimatedKg == 0 ? 1 : p.estimatedKg);
      for (final i in p.items) {
        final w = i.estimatedKg * factor;
        kg += w;
        co2 += w * category(i.categoryId).co2PerKg;
        if (i.categoryId == 'paper' || i.categoryId == 'cardboard') fibre += w;
      }
    }
    return MemberStats(
      totalKg: kg,
      totalRequests: mine.length,
      completed: done.length,
      active: mine.where((p) => p.status.isActive).length,
      co2Kg: co2,
      // ~17 trees per tonne of paper recycled.
      treesSaved: fibre * 17 / 1000,
      energyKwh: kg * 1.4,
    );
  }

  // ----------------------------------------------------------- mutations
  Future<PickupRequest> submit({
    required UserModel member,
    required List<PickupItem> items,
    required List<String> localPhotos,
    required String address,
    required DateTime date,
    required String timeSlot,
    double? latitude,
    double? longitude,
    String notes = '',
  }) async {
    _busy = true;
    notifyListeners();
    try {
      final urls = <String>[];
      for (final path in localPhotos) {
        urls.add(await _storage.uploadImage(path,
            folder: UploadFolder.recyclables));
      }
      final now = DateTime.now();
      final request = await _api.createPickup(PickupRequest(
        id: 'EC-${_nextId++}',
        memberId: member.id,
        memberName: member.fullName,
        memberPhone: member.phone,
        items: items,
        photoPaths: urls,
        address: address,
        latitude: latitude,
        longitude: longitude,
        scheduledDate: date,
        timeSlot: timeSlot,
        notes: notes,
        status: PickupStatus.pending,
        history: {PickupStatus.pending: now},
        createdAt: now,
      ));
      _pickups.insert(0, request);
      return request;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Simulates the admin/back-office moving a request one step forward.
  /// In Phase 2 these transitions come from the Laravel admin dashboard.
  Future<PickupRequest?> advance(String id) async {
    final p = byId(id);
    final next = p?.status.next;
    if (p == null || next == null) return p;

    var updated = p.copyWith(
      status: next,
      history: {...p.history, next: DateTime.now()},
    );

    switch (next) {
      case PickupStatus.assigned:
        updated = updated.copyWith(
          operatorId: MockData.operator.id,
          operatorName: MockData.operator.fullName,
          operatorPhone: MockData.operator.phone,
        );
        _notifications.push(
          userId: MockData.operator.id,
          title: 'New job assigned',
          message: '${p.id} · ${p.memberName} · ${p.timeSlot}.',
          type: NotificationType.assigned,
          requestId: p.id,
        );
      case PickupStatus.collected:
        updated = updated.copyWith(actualKg: p.actualKg ?? p.estimatedKg);
      case PickupStatus.completed:
        final pts = estimatePoints(p.items, actualKg: p.effectiveKg);
        updated = updated.copyWith(pointsEarned: pts);
      default:
        break;
    }

    await _save(updated);
    _notifyMember(updated);
    if (next == PickupStatus.completed) {
      await _rewards.credit(
        userId: updated.memberId,
        points: updated.pointsEarned,
        requestId: updated.id,
      );
    }
    return updated;
  }

  /// Operator confirms pickup with the weighed amount and a verification photo.
  Future<PickupRequest?> markCollected(
    String id, {
    required double actualKg,
    String? localPhoto,
  }) async {
    final p = byId(id);
    if (p == null) return null;
    _busy = true;
    notifyListeners();
    try {
      final photoUrl = localPhoto == null
          ? null
          : await _storage.uploadImage(localPhoto,
              folder: UploadFolder.verification);
      final updated = p.copyWith(
        status: PickupStatus.collected,
        history: {...p.history, PickupStatus.collected: DateTime.now()},
        actualKg: actualKg,
        verificationPhotoPath: photoUrl,
      );
      await _save(updated);
      _notifyMember(updated);
      return updated;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Operator could not complete the pickup.
  Future<PickupRequest?> reject(String id, String reason) async {
    final p = byId(id);
    if (p == null) return null;
    final updated = p.copyWith(
      status: PickupStatus.rejected,
      history: {...p.history, PickupStatus.rejected: DateTime.now()},
      rejectionReason: reason,
    );
    await _save(updated);
    _notifications.push(
      userId: p.memberId,
      title: 'Collection unsuccessful',
      message: '${p.id}: $reason',
      type: NotificationType.general,
      requestId: p.id,
    );
    return updated;
  }

  Future<void> _save(PickupRequest p) async {
    await _api.updatePickup(p);
    final i = _pickups.indexWhere((x) => x.id == p.id);
    if (i >= 0) _pickups[i] = p;
    notifyListeners();
  }

  void _notifyMember(PickupRequest p) {
    final (title, msg, type) = switch (p.status) {
      PickupStatus.approved => (
          'Request approved',
          'Your collection request ${p.id} has been approved.',
          NotificationType.approved
        ),
      PickupStatus.assigned => (
          'Operator assigned',
          '${p.operatorName} will collect request ${p.id}.',
          NotificationType.assigned
        ),
      PickupStatus.collected => (
          'Recyclables collected',
          '${p.effectiveKg.toStringAsFixed(1)} kg collected for ${p.id}.',
          NotificationType.collected
        ),
      PickupStatus.verified => (
          'Collection verified',
          'Your materials for ${p.id} have been weighed and verified.',
          NotificationType.collected
        ),
      PickupStatus.completed => (
          'Collection completed',
          '${p.id} is complete. Thank you for recycling!',
          NotificationType.completed
        ),
      _ => ('', '', NotificationType.general),
    };
    if (title.isEmpty) return;
    _notifications.push(
      userId: p.memberId,
      title: title,
      message: msg,
      type: type,
      requestId: p.id,
    );
  }
}
