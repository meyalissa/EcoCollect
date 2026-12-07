import 'package:flutter/material.dart';

enum RewardType {
  recyclingVoucher('Recycling Vouchers'),
  merchandise('Eco Merchandise'),
  shoppingVoucher('Shopping Vouchers'),
  lifestyle('Sustainable Living');

  final String label;
  const RewardType(this.label);
}

class Reward {
  final String id;
  final String name;
  final String description;
  final int pointsRequired;
  final RewardType type;
  final IconData icon;
  final String partner;
  final int stock;
  final String validity;

  const Reward({
    required this.id,
    required this.name,
    required this.description,
    required this.pointsRequired,
    required this.type,
    required this.icon,
    required this.partner,
    required this.stock,
    required this.validity,
  });
}

enum PointsTxType { earned, redeemed }

/// One line in a member's points ledger.
class PointsTransaction {
  final String id;
  final String userId;
  final PointsTxType type;
  final int points;
  final String description;
  final DateTime date;

  /// Pickup id for earned points, voucher code for redemptions.
  final String reference;

  const PointsTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.points,
    required this.description,
    required this.date,
    required this.reference,
  });
}
