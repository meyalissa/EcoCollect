import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/notification_model.dart';
import '../models/pickup_request_model.dart';
import '../models/recycling_category_model.dart';
import '../models/recycling_centre_model.dart';
import '../models/reward_model.dart';
import '../models/user_model.dart';

/// Seed data for Phase 1. Dates are relative to app start so the demo always
/// looks current. Replaced by the Laravel API in Phase 2.
class MockData {
  MockData._();

  static final DateTime _now = DateTime.now();
  static DateTime _daysAgo(int d, [int h = 10]) =>
      DateTime(_now.year, _now.month, _now.day - d, h);
  static DateTime _daysAhead(int d) =>
      DateTime(_now.year, _now.month, _now.day + d);

  // ---------------------------------------------------------------- accounts
  static const demoPassword = 'password123';

  static final member = UserModel(
    id: 'u1',
    fullName: 'Melissa Hana',
    email: 'member@ecocollect.my',
    phone: '012-345 6789',
    role: UserRole.member,
    address: 'No. 12, Jalan Kenanga 3/5, Seksyen 3, 40000 Shah Alam, Selangor',
    joinedAt: _daysAgo(210),
  );

  static final operator = UserModel(
    id: 'op1',
    fullName: 'Aiman Hakim',
    email: 'operator@ecocollect.my',
    phone: '017-882 4410',
    role: UserRole.operator,
    address: 'EcoCollect Hub, Seksyen 13, Shah Alam',
    joinedAt: _daysAgo(400),
  );

  static List<UserModel> get users => [member, operator];

  // -------------------------------------------------------------- categories
  static const categories = <RecyclingCategory>[
    RecyclingCategory(
      id: 'plastic',
      name: 'Plastic',
      shortDescription: 'Bottles, containers and packaging',
      description:
          'Rigid and flexible plastics marked with resin codes 1, 2 and 5 are '
          'sorted, shredded and turned into pellets for new products.',
      pointsPerKg: 20,
      icon: Icons.local_drink_outlined,
      tint: AppColors.softGreen,
      acceptedExamples: [
        'PET drink bottles (#1)',
        'HDPE detergent & shampoo bottles (#2)',
        'PP food containers (#5)',
        'Clean plastic bags and film',
      ],
      notAccepted: ['Styrofoam', 'Cling wrap', 'Plastic with food residue'],
      preparation: [
        'Empty and rinse every container.',
        'Remove caps and pumps; recycle them separately.',
        'Flatten bottles to save space.',
        'Keep plastics dry and in one bag.',
      ],
      co2PerKg: 1.5,
    ),
    RecyclingCategory(
      id: 'paper',
      name: 'Paper',
      shortDescription: 'Newspapers, office paper, books',
      description:
          'Clean, dry paper is pulped and remade into new paper products. '
          'Every tonne recycled saves around 17 trees.',
      pointsPerKg: 15,
      icon: Icons.description_outlined,
      tint: AppColors.softYellow,
      acceptedExamples: [
        'Newspapers and magazines',
        'Office and printer paper',
        'Books without hard covers',
        'Envelopes and junk mail',
      ],
      notAccepted: ['Tissue paper', 'Wax-coated paper', 'Wet or oily paper'],
      preparation: [
        'Remove plastic wrapping and binder clips.',
        'Keep paper dry and clean.',
        'Stack and tie with string.',
      ],
      co2PerKg: 0.9,
    ),
    RecyclingCategory(
      id: 'glass',
      name: 'Glass',
      shortDescription: 'Jars and bottles of any colour',
      description:
          'Glass can be recycled endlessly without losing quality. Bottles '
          'and jars are crushed into cullet and melted into new glass.',
      pointsPerKg: 10,
      icon: Icons.wine_bar_outlined,
      tint: AppColors.softGreen,
      acceptedExamples: [
        'Beverage bottles',
        'Food jars (sauce, jam)',
        'Clear, green and brown glass',
      ],
      notAccepted: ['Window glass', 'Mirrors', 'Ceramics', 'Light bulbs'],
      preparation: [
        'Rinse out food and drink residue.',
        'Remove lids and corks.',
        'Wrap broken glass in newspaper and label it.',
      ],
      co2PerKg: 0.3,
    ),
    RecyclingCategory(
      id: 'metal',
      name: 'Metal',
      shortDescription: 'Aluminium and steel cans',
      description:
          'Aluminium and steel are among the most valuable recyclables. '
          'Recycling aluminium uses 95% less energy than making it new.',
      pointsPerKg: 30,
      icon: Icons.hardware_outlined,
      tint: AppColors.softYellow,
      acceptedExamples: [
        'Aluminium drink cans',
        'Steel food tins',
        'Clean aluminium foil and trays',
        'Metal bottle caps',
      ],
      notAccepted: ['Aerosol cans with contents', 'Paint tins', 'Gas tanks'],
      preparation: [
        'Rinse cans and tins.',
        'Crush aluminium cans to save space.',
        'Ball up foil into a fist-sized lump.',
      ],
      co2PerKg: 4.0,
    ),
    RecyclingCategory(
      id: 'electronics',
      name: 'Electronics',
      shortDescription: 'Phones, chargers, small devices',
      description:
          'E-waste contains valuable metals and hazardous parts. Licensed '
          'partners recover gold, copper and rare earths safely.',
      pointsPerKg: 50,
      icon: Icons.devices_other_outlined,
      tint: AppColors.softGreen,
      acceptedExamples: [
        'Mobile phones and tablets',
        'Chargers and cables',
        'Keyboards, mice and routers',
        'Small kitchen appliances',
      ],
      notAccepted: ['Leaking batteries', 'Large white goods (fridges)'],
      preparation: [
        'Back up and wipe personal data.',
        'Remove batteries where possible.',
        'Bundle cables with a rubber band.',
      ],
      co2PerKg: 2.5,
    ),
    RecyclingCategory(
      id: 'cardboard',
      name: 'Cardboard',
      shortDescription: 'Boxes and packaging board',
      description:
          'Corrugated boxes and paperboard are pulped into new packaging. '
          'Flattened, dry cardboard earns the best rate.',
      pointsPerKg: 12,
      icon: Icons.inventory_2_outlined,
      tint: AppColors.softYellow,
      acceptedExamples: [
        'Delivery and shipping boxes',
        'Cereal and tissue boxes',
        'Egg cartons',
      ],
      notAccepted: ['Pizza boxes with grease', 'Wax-coated boxes'],
      preparation: [
        'Remove tape, labels and foam inserts.',
        'Flatten every box.',
        'Keep cardboard dry.',
      ],
      co2PerKg: 0.8,
    ),
  ];

  // ----------------------------------------------------------------- centres
  static const centres = <RecyclingCentre>[
    RecyclingCentre(
      id: 'c1',
      name: 'Shah Alam Community Recycling Hub',
      address: 'Jalan Plumbum 7/102, Seksyen 7, 40000 Shah Alam',
      latitude: 3.0738,
      longitude: 101.4990,
      acceptedCategoryIds: ['plastic', 'paper', 'metal', 'cardboard'],
      openingHours: 'Mon–Sat, 8:00 AM – 6:00 PM',
      phone: '03-5510 2233',
      isOpenNow: true,
      rating: 4.7,
    ),
    RecyclingCentre(
      id: 'c2',
      name: 'GreenCycle Buy-Back Centre',
      address: 'Lot 22, Jalan Utarid U5/12, Seksyen U5, Shah Alam',
      latitude: 3.1013,
      longitude: 101.5065,
      acceptedCategoryIds: ['plastic', 'glass', 'metal', 'paper'],
      openingHours: 'Daily, 9:00 AM – 7:00 PM',
      phone: '03-7845 1190',
      isOpenNow: true,
      rating: 4.5,
    ),
    RecyclingCentre(
      id: 'c3',
      name: 'E-Waste Collection Point i-City',
      address: 'Persiaran Multimedia, i-City, Seksyen 7, Shah Alam',
      latitude: 3.0652,
      longitude: 101.4848,
      acceptedCategoryIds: ['electronics', 'metal'],
      openingHours: 'Mon–Fri, 10:00 AM – 8:00 PM',
      phone: '03-5521 8800',
      isOpenNow: false,
      rating: 4.3,
    ),
    RecyclingCentre(
      id: 'c4',
      name: 'Klang Valley Paper & Board Depot',
      address: 'Jalan Kebun Nenas, Seksyen 32, 40460 Shah Alam',
      latitude: 3.0254,
      longitude: 101.5163,
      acceptedCategoryIds: ['paper', 'cardboard'],
      openingHours: 'Mon–Sat, 8:30 AM – 5:30 PM',
      phone: '03-5121 4567',
      isOpenNow: true,
      rating: 4.1,
    ),
    RecyclingCentre(
      id: 'c5',
      name: 'Setia Alam Eco Drop-Off',
      address: 'Jalan Setia Prima, Setia Alam, 40170 Shah Alam',
      latitude: 3.1095,
      longitude: 101.4615,
      acceptedCategoryIds: ['plastic', 'glass', 'paper', 'cardboard', 'metal'],
      openingHours: 'Daily, 7:00 AM – 9:00 PM',
      phone: '03-3343 9001',
      isOpenNow: true,
      rating: 4.8,
    ),
  ];

  // ----------------------------------------------------------------- pickups
  static Map<PickupStatus, DateTime> _hist(
      PickupStatus upTo, int startDaysAgo) {
    final map = <PickupStatus, DateTime>{};
    for (var i = 0; i <= PickupStatus.flow.indexOf(upTo); i++) {
      map[PickupStatus.flow[i]] = _daysAgo(startDaysAgo).add(
        Duration(hours: i * 7),
      );
    }
    return map;
  }

  static List<PickupRequest> get pickups => [
        PickupRequest(
          id: 'EC-1024',
          memberId: member.id,
          memberName: member.fullName,
          memberPhone: member.phone,
          items: const [
            PickupItem(categoryId: 'plastic', estimatedKg: 3.5),
            PickupItem(categoryId: 'cardboard', estimatedKg: 4),
          ],
          address: member.address,
          latitude: 3.0733,
          longitude: 101.5185,
          scheduledDate: _daysAhead(1),
          timeSlot: '10:00 AM – 12:00 PM',
          notes: 'Bags are at the front gate.',
          status: PickupStatus.assigned,
          history: _hist(PickupStatus.assigned, 2),
          createdAt: _daysAgo(2),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
        ),
        PickupRequest(
          id: 'EC-1019',
          memberId: member.id,
          memberName: member.fullName,
          memberPhone: member.phone,
          items: const [PickupItem(categoryId: 'electronics', estimatedKg: 2)],
          address: member.address,
          scheduledDate: _daysAhead(3),
          timeSlot: '2:00 PM – 4:00 PM',
          status: PickupStatus.pending,
          history: _hist(PickupStatus.pending, 0),
          createdAt: _daysAgo(0, 9),
        ),
        PickupRequest(
          id: 'EC-1012',
          memberId: member.id,
          memberName: member.fullName,
          memberPhone: member.phone,
          items: const [
            PickupItem(categoryId: 'paper', estimatedKg: 6),
            PickupItem(categoryId: 'metal', estimatedKg: 1.5),
          ],
          address: member.address,
          scheduledDate: _daysAgo(6),
          timeSlot: '8:00 AM – 10:00 AM',
          status: PickupStatus.completed,
          history: _hist(PickupStatus.completed, 9),
          createdAt: _daysAgo(9),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
          actualKg: 7.8,
          pointsEarned: 141,
        ),
        PickupRequest(
          id: 'EC-1006',
          memberId: member.id,
          memberName: member.fullName,
          memberPhone: member.phone,
          items: const [
            PickupItem(categoryId: 'plastic', estimatedKg: 5),
            PickupItem(categoryId: 'glass', estimatedKg: 4),
          ],
          address: member.address,
          scheduledDate: _daysAgo(18),
          timeSlot: '10:00 AM – 12:00 PM',
          status: PickupStatus.completed,
          history: _hist(PickupStatus.completed, 21),
          createdAt: _daysAgo(21),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
          actualKg: 9.2,
          pointsEarned: 142,
        ),
        PickupRequest(
          id: 'EC-0998',
          memberId: member.id,
          memberName: member.fullName,
          memberPhone: member.phone,
          items: const [PickupItem(categoryId: 'glass', estimatedKg: 1)],
          address: member.address,
          scheduledDate: _daysAgo(30),
          timeSlot: '4:00 PM – 6:00 PM',
          status: PickupStatus.rejected,
          history: {
            PickupStatus.pending: _daysAgo(33),
            PickupStatus.rejected: _daysAgo(32),
          },
          createdAt: _daysAgo(33),
          rejectionReason:
              'Below the 2 kg minimum. Please combine with your next pickup.',
        ),
        PickupRequest(
          id: 'EC-0987',
          memberId: member.id,
          memberName: member.fullName,
          memberPhone: member.phone,
          items: const [
            PickupItem(categoryId: 'cardboard', estimatedKg: 8),
            PickupItem(categoryId: 'paper', estimatedKg: 3),
          ],
          address: member.address,
          scheduledDate: _daysAgo(44),
          timeSlot: '8:00 AM – 10:00 AM',
          status: PickupStatus.completed,
          history: _hist(PickupStatus.completed, 47),
          createdAt: _daysAgo(47),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
          actualKg: 11.4,
          pointsEarned: 147,
        ),
        // Jobs for other members, visible to the operator.
        PickupRequest(
          id: 'EC-1021',
          memberId: 'u2',
          memberName: 'Nur Aisyah Kamal',
          memberPhone: '013-221 9087',
          items: const [
            PickupItem(categoryId: 'paper', estimatedKg: 5),
            PickupItem(categoryId: 'plastic', estimatedKg: 2),
          ],
          address: 'No. 8, Jalan Anggerik 9/3, Seksyen 9, Shah Alam',
          latitude: 3.0802,
          longitude: 101.5101,
          scheduledDate: _daysAgo(0),
          timeSlot: '8:00 AM – 10:00 AM',
          notes: 'Call when you arrive; guard house will open the gate.',
          status: PickupStatus.assigned,
          history: _hist(PickupStatus.assigned, 3),
          createdAt: _daysAgo(3),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
        ),
        PickupRequest(
          id: 'EC-1022',
          memberId: 'u3',
          memberName: 'Daniel Lim',
          memberPhone: '016-554 0021',
          items: const [
            PickupItem(categoryId: 'electronics', estimatedKg: 3),
            PickupItem(categoryId: 'metal', estimatedKg: 2.5),
          ],
          address: 'B-12-3, Residensi Alam Damai, Seksyen 13, Shah Alam',
          latitude: 3.0890,
          longitude: 101.5372,
          scheduledDate: _daysAgo(0),
          timeSlot: '2:00 PM – 4:00 PM',
          notes: 'Old laptop and two routers.',
          status: PickupStatus.assigned,
          history: _hist(PickupStatus.assigned, 2),
          createdAt: _daysAgo(2),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
        ),
        PickupRequest(
          id: 'EC-1017',
          memberId: 'u4',
          memberName: 'Siti Rahmah Idris',
          memberPhone: '019-330 7712',
          items: const [PickupItem(categoryId: 'cardboard', estimatedKg: 12)],
          address: 'No. 41, Jalan Pelukis U1/46, Glenmarie, Shah Alam',
          scheduledDate: _daysAgo(1),
          timeSlot: '10:00 AM – 12:00 PM',
          status: PickupStatus.collected,
          history: _hist(PickupStatus.collected, 4),
          createdAt: _daysAgo(4),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
          actualKg: 11.6,
        ),
        PickupRequest(
          id: 'EC-1009',
          memberId: 'u5',
          memberName: 'Arjun Kumar',
          memberPhone: '012-908 3345',
          items: const [
            PickupItem(categoryId: 'glass', estimatedKg: 6),
            PickupItem(categoryId: 'plastic', estimatedKg: 3),
          ],
          address: 'No. 3, Jalan Sutera 2, Bukit Jelutong, Shah Alam',
          scheduledDate: _daysAgo(8),
          timeSlot: '4:00 PM – 6:00 PM',
          status: PickupStatus.completed,
          history: _hist(PickupStatus.completed, 10),
          createdAt: _daysAgo(10),
          operatorId: operator.id,
          operatorName: operator.fullName,
          operatorPhone: operator.phone,
          actualKg: 9.4,
          pointsEarned: 118,
        ),
      ];

  // ----------------------------------------------------------------- rewards
  static const rewards = <Reward>[
    Reward(
      id: 'r1',
      name: 'RM5 Recycling Voucher',
      description:
          'Redeem at any EcoCollect partner buy-back centre for a cash top-up '
          'on your next drop-off.',
      pointsRequired: 500,
      type: RewardType.recyclingVoucher,
      icon: Icons.recycling,
      partner: 'EcoCollect Partner Centres',
      stock: 120,
      validity: 'Valid for 60 days',
    ),
    Reward(
      id: 'r2',
      name: 'Bamboo Cutlery Set',
      description:
          'Travel set with fork, spoon, chopsticks and straw in a cotton '
          'pouch. Say goodbye to single-use cutlery.',
      pointsRequired: 800,
      type: RewardType.merchandise,
      icon: Icons.restaurant_outlined,
      partner: 'Hijau Living Co.',
      stock: 35,
      validity: 'Collect within 30 days',
    ),
    Reward(
      id: 'r3',
      name: 'RM10 Grocery Voucher',
      description: 'Spend at participating supermarkets nationwide.',
      pointsRequired: 1000,
      type: RewardType.shoppingVoucher,
      icon: Icons.shopping_basket_outlined,
      partner: 'FreshMart',
      stock: 80,
      validity: 'Valid for 90 days',
    ),
    Reward(
      id: 'r4',
      name: 'Insulated Steel Bottle',
      description:
          '500 ml double-wall bottle that keeps drinks cold for 24 hours.',
      pointsRequired: 1200,
      type: RewardType.merchandise,
      icon: Icons.water_drop_outlined,
      partner: 'EcoCollect Store',
      stock: 20,
      validity: 'Collect within 30 days',
    ),
    Reward(
      id: 'r5',
      name: 'Herb Garden Starter Kit',
      description:
          'Biodegradable pots, organic soil and basil, mint and chilli seeds.',
      pointsRequired: 900,
      type: RewardType.lifestyle,
      icon: Icons.yard_outlined,
      partner: 'Taman Kita',
      stock: 40,
      validity: 'Collect within 30 days',
    ),
    Reward(
      id: 'r6',
      name: 'Beeswax Food Wraps',
      description: 'Set of three reusable wraps to replace cling film.',
      pointsRequired: 700,
      type: RewardType.lifestyle,
      icon: Icons.layers_outlined,
      partner: 'Hijau Living Co.',
      stock: 50,
      validity: 'Collect within 30 days',
    ),
    Reward(
      id: 'r7',
      name: 'RM20 Shopping Voucher',
      description: 'Use online or in-store at partner lifestyle retailers.',
      pointsRequired: 1800,
      type: RewardType.shoppingVoucher,
      icon: Icons.local_mall_outlined,
      partner: 'Kedai Lestari',
      stock: 30,
      validity: 'Valid for 90 days',
    ),
    Reward(
      id: 'r8',
      name: 'Free Bulky Pickup Pass',
      description:
          'One complimentary pickup for bulky recyclables over 30 kg.',
      pointsRequired: 600,
      type: RewardType.recyclingVoucher,
      icon: Icons.local_shipping_outlined,
      partner: 'EcoCollect',
      stock: 60,
      validity: 'Valid for 120 days',
    ),
  ];

  static List<PointsTransaction> get ledger => [
        PointsTransaction(
          id: 't1',
          userId: member.id,
          type: PointsTxType.earned,
          points: 1420,
          description: 'Welcome bonus & earlier collections',
          date: _daysAgo(120),
          reference: 'OPENING',
        ),
        PointsTransaction(
          id: 't2',
          userId: member.id,
          type: PointsTxType.earned,
          points: 147,
          description: 'Collection EC-0987 completed',
          date: _daysAgo(42),
          reference: 'EC-0987',
        ),
        PointsTransaction(
          id: 't3',
          userId: member.id,
          type: PointsTxType.redeemed,
          points: 600,
          description: 'Free Bulky Pickup Pass',
          date: _daysAgo(35),
          reference: 'ECO-7Q2K',
        ),
        PointsTransaction(
          id: 't4',
          userId: member.id,
          type: PointsTxType.earned,
          points: 142,
          description: 'Collection EC-1006 completed',
          date: _daysAgo(16),
          reference: 'EC-1006',
        ),
        PointsTransaction(
          id: 't5',
          userId: member.id,
          type: PointsTxType.earned,
          points: 141,
          description: 'Collection EC-1012 completed',
          date: _daysAgo(4),
          reference: 'EC-1012',
        ),
      ];

  // ----------------------------------------------------------- notifications
  static List<AppNotification> get notifications => [
        AppNotification(
          id: 'n1',
          userId: member.id,
          title: 'Operator assigned',
          message: 'Aiman Hakim will collect request EC-1024 tomorrow.',
          type: NotificationType.assigned,
          createdAt: _now.subtract(const Duration(hours: 3)),
          requestId: 'EC-1024',
        ),
        AppNotification(
          id: 'n2',
          userId: member.id,
          title: 'Request approved',
          message: 'Your collection request EC-1024 has been approved.',
          type: NotificationType.approved,
          createdAt: _now.subtract(const Duration(hours: 20)),
          requestId: 'EC-1024',
        ),
        AppNotification(
          id: 'n3',
          userId: member.id,
          title: 'Reward points credited',
          message: '141 points from collection EC-1012 are now available.',
          type: NotificationType.pointsCredited,
          createdAt: _daysAgo(4),
          isRead: true,
          requestId: 'EC-1012',
        ),
        AppNotification(
          id: 'n4',
          userId: member.id,
          title: 'Collection completed',
          message: '7.8 kg of paper and metal verified for EC-1012. Thank you!',
          type: NotificationType.completed,
          createdAt: _daysAgo(5),
          isRead: true,
          requestId: 'EC-1012',
        ),
        AppNotification(
          id: 'n5',
          userId: member.id,
          title: 'Redemption successful',
          message: 'Your Free Bulky Pickup Pass code is ECO-7Q2K.',
          type: NotificationType.redemption,
          createdAt: _daysAgo(35),
          isRead: true,
        ),
        AppNotification(
          id: 'n6',
          userId: operator.id,
          title: 'New job assigned',
          message: 'EC-1022 · Daniel Lim · today 2:00 PM – 4:00 PM.',
          type: NotificationType.assigned,
          createdAt: _now.subtract(const Duration(hours: 5)),
          requestId: 'EC-1022',
        ),
        AppNotification(
          id: 'n7',
          userId: operator.id,
          title: 'New job assigned',
          message: 'EC-1024 · Melissa Hana · tomorrow 10:00 AM – 12:00 PM.',
          type: NotificationType.assigned,
          createdAt: _now.subtract(const Duration(hours: 3)),
          requestId: 'EC-1024',
        ),
      ];

  static const timeSlots = [
    '8:00 AM – 10:00 AM',
    '10:00 AM – 12:00 PM',
    '2:00 PM – 4:00 PM',
    '4:00 PM – 6:00 PM',
  ];
}
