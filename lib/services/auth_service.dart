import '../data/mock_data.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

/// Authentication contract.
///
/// Phase 2: `FirebaseAuthService` implements this with
/// `FirebaseAuth.signInWithEmailAndPassword`, then loads the profile and role
/// from the Laravel API using the Firebase ID token.
abstract class AuthService {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  });
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();

  /// Restores a remembered session (Firebase: `FirebaseAuth.currentUser`).
  Future<UserModel?> restoreSession(String email);
}

class MockAuthService implements AuthService {
  final Map<String, UserModel> _users = {
    for (final u in MockData.users) u.email: u,
  };
  final Map<String, String> _passwords = {
    for (final u in MockData.users) u.email: MockData.demoPassword,
  };

  static const _latency = Duration(milliseconds: 700);

  @override
  Future<UserModel> signIn(String email, String password) async {
    await Future.delayed(_latency);
    final key = email.trim().toLowerCase();
    final user = _users[key];
    if (user == null || _passwords[key] != password) {
      throw AuthException('Incorrect email or password.');
    }
    return user;
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    await Future.delayed(_latency);
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      throw AuthException('An account with this email already exists.');
    }
    final user = UserModel(
      id: 'u${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: key,
      phone: phone.trim(),
      role: UserRole.member,
      joinedAt: DateTime.now(),
    );
    _users[key] = user;
    _passwords[key] = password;
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      Future.delayed(_latency);

  @override
  Future<void> signOut() => Future.delayed(const Duration(milliseconds: 200));

  @override
  Future<UserModel?> restoreSession(String email) async =>
      _users[email.trim().toLowerCase()];
}
