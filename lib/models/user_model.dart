enum UserRole { member, operator, admin }

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final String address;
  final DateTime joinedAt;

  /// Remote URL once profile photos move to S3; null uses initials.
  final String? avatarUrl;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.joinedAt,
    this.address = '',
    this.avatarUrl,
  });

  String get firstName => fullName.split(' ').first;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  UserModel copyWith({String? fullName, String? phone, String? address}) =>
      UserModel(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email,
        phone: phone ?? this.phone,
        role: role,
        joinedAt: joinedAt,
        address: address ?? this.address,
        avatarUrl: avatarUrl,
      );

  /// Shape expected from the Laravel `/api/users/{id}` endpoint.
  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: '${j['id']}',
        fullName: j['full_name'] as String,
        email: j['email'] as String,
        phone: j['phone'] as String? ?? '',
        role: UserRole.values.byName(j['role'] as String),
        address: j['address'] as String? ?? '',
        joinedAt: DateTime.parse(j['created_at'] as String),
        avatarUrl: j['avatar_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'role': role.name,
        'address': address,
        'created_at': joinedAt.toIso8601String(),
        'avatar_url': avatarUrl,
      };
}
