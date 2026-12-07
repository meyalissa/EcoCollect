import 'package:eco_collect/data/mock_data.dart';
import 'package:eco_collect/models/pickup_request_model.dart';
import 'package:eco_collect/providers/collection_controller.dart';
import 'package:eco_collect/providers/notification_controller.dart';
import 'package:eco_collect/providers/reward_controller.dart';
import 'package:eco_collect/services/api_service.dart';
import 'package:eco_collect/services/auth_service.dart';
import 'package:eco_collect/services/aws_storage_service.dart';
import 'package:eco_collect/services/firebase_service.dart';
import 'package:eco_collect/services/maps_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late NotificationController notifications;
  late RewardController rewards;
  late CollectionController collections;

  setUp(() async {
    final api = MockApiService();
    notifications = NotificationController(api, MockFirebaseService());
    rewards = RewardController(api, notifications);
    collections = CollectionController(api, MockAwsStorageService(),
        MockMapsService(), rewards, notifications);
    await Future.wait([notifications.load(), rewards.load(), collections.load()]);
  });

  test('mock login accepts demo password and rejects a wrong one', () async {
    final auth = MockAuthService();
    final user = await auth.signIn(MockData.member.email, MockData.demoPassword);
    expect(user.id, MockData.member.id);
    expect(() => auth.signIn(MockData.member.email, 'nope'),
        throwsA(isA<AuthException>()));
  });

  test('booking → full status flow credits points to the member', () async {
    final member = MockData.member;
    final before = rewards.balance(member.id);

    final req = await collections.submit(
      member: member,
      items: const [PickupItem(categoryId: 'metal', estimatedKg: 3)],
      localPhotos: const [],
      address: member.address,
      date: DateTime.now().add(const Duration(days: 2)),
      timeSlot: MockData.timeSlots.first,
    );
    expect(req.status, PickupStatus.pending);
    expect(collections.forMember(member.id).first.id, req.id);

    for (var i = 0; i < 5; i++) {
      await collections.advance(req.id);
    }
    final done = collections.byId(req.id)!;
    expect(done.status, PickupStatus.completed);
    expect(done.operatorId, MockData.operator.id);
    expect(done.pointsEarned, 90); // 3 kg × 30 pts
    expect(rewards.balance(member.id), before + 90);
  });

  test('redeeming deducts points and rejects when balance is too low',
      () async {
    final id = MockData.member.id;
    final reward = rewards.rewards.firstWhere((r) => r.id == 'r1');
    final before = rewards.balance(id);
    final tx = await rewards.redeem(id, reward);
    expect(tx.reference, startsWith('ECO-'));
    expect(rewards.balance(id), before - reward.pointsRequired);

    final pricey = rewards.rewards.reduce(
        (a, b) => a.pointsRequired > b.pointsRequired ? a : b);
    while (rewards.balance(id) >= pricey.pointsRequired) {
      await rewards.redeem(id, pricey);
    }
    expect(() => rewards.redeem(id, pricey),
        throwsA(isA<InsufficientPointsException>()));
  });
}
