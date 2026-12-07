enum PickupStatus {
  pending,
  approved,
  assigned,
  collected,
  verified,
  completed,
  rejected;

  String get label => switch (this) {
        PickupStatus.pending => 'Pending',
        PickupStatus.approved => 'Approved',
        PickupStatus.assigned => 'Assigned',
        PickupStatus.collected => 'Collected',
        PickupStatus.verified => 'Verified',
        PickupStatus.completed => 'Completed',
        PickupStatus.rejected => 'Rejected',
      };

  String get description => switch (this) {
        PickupStatus.pending => 'Request submitted and awaiting review.',
        PickupStatus.approved => 'Request approved by the EcoCollect team.',
        PickupStatus.assigned => 'A collection operator has been assigned.',
        PickupStatus.collected => 'Recyclables collected from your address.',
        PickupStatus.verified => 'Materials weighed and verified at the hub.',
        PickupStatus.completed => 'Reward points credited to your account.',
        PickupStatus.rejected => 'Request could not be fulfilled.',
      };

  /// The six-step happy path shown in the tracking timeline.
  static const flow = [
    PickupStatus.pending,
    PickupStatus.approved,
    PickupStatus.assigned,
    PickupStatus.collected,
    PickupStatus.verified,
    PickupStatus.completed,
  ];

  bool get isActive =>
      this != PickupStatus.completed && this != PickupStatus.rejected;

  PickupStatus? get next {
    final i = flow.indexOf(this);
    if (i < 0 || i == flow.length - 1) return null;
    return flow[i + 1];
  }
}

class PickupItem {
  final String categoryId;
  final double estimatedKg;

  const PickupItem({required this.categoryId, required this.estimatedKg});
}

class PickupRequest {
  final String id;
  final String memberId;
  final String memberName;
  final String memberPhone;
  final List<PickupItem> items;

  /// Local paths in Phase 1; S3 object URLs once AwsStorageService is live.
  final List<String> photoPaths;
  final String address;
  final double? latitude;
  final double? longitude;
  final DateTime scheduledDate;
  final String timeSlot;
  final String notes;
  final PickupStatus status;
  final Map<PickupStatus, DateTime> history;
  final String? operatorId;
  final String? operatorName;
  final String? operatorPhone;
  final double? actualKg;
  final int pointsEarned;
  final String? verificationPhotoPath;
  final String? rejectionReason;
  final DateTime createdAt;

  const PickupRequest({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.memberPhone,
    required this.items,
    required this.address,
    required this.scheduledDate,
    required this.timeSlot,
    required this.status,
    required this.history,
    required this.createdAt,
    this.photoPaths = const [],
    this.latitude,
    this.longitude,
    this.notes = '',
    this.operatorId,
    this.operatorName,
    this.operatorPhone,
    this.actualKg,
    this.pointsEarned = 0,
    this.verificationPhotoPath,
    this.rejectionReason,
  });

  double get estimatedKg => items.fold(0, (sum, i) => sum + i.estimatedKg);

  /// Verified weight once known, otherwise the member's estimate.
  double get effectiveKg => actualKg ?? estimatedKg;

  List<String> get categoryIds => items.map((i) => i.categoryId).toList();

  PickupRequest copyWith({
    PickupStatus? status,
    Map<PickupStatus, DateTime>? history,
    String? operatorId,
    String? operatorName,
    String? operatorPhone,
    double? actualKg,
    int? pointsEarned,
    String? verificationPhotoPath,
    String? rejectionReason,
  }) =>
      PickupRequest(
        id: id,
        memberId: memberId,
        memberName: memberName,
        memberPhone: memberPhone,
        items: items,
        photoPaths: photoPaths,
        address: address,
        latitude: latitude,
        longitude: longitude,
        scheduledDate: scheduledDate,
        timeSlot: timeSlot,
        notes: notes,
        createdAt: createdAt,
        status: status ?? this.status,
        history: history ?? this.history,
        operatorId: operatorId ?? this.operatorId,
        operatorName: operatorName ?? this.operatorName,
        operatorPhone: operatorPhone ?? this.operatorPhone,
        actualKg: actualKg ?? this.actualKg,
        pointsEarned: pointsEarned ?? this.pointsEarned,
        verificationPhotoPath:
            verificationPhotoPath ?? this.verificationPhotoPath,
        rejectionReason: rejectionReason ?? this.rejectionReason,
      );
}
