import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._auth, this._api);

  final AuthService _auth;
  final ApiService _api;

  static const _kSession = 'session_email';
  static const _kRemember = 'remember_email';

  UserModel? _user;
  bool _busy = false;
  bool _ready = false;
  String? _rememberedEmail;

  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isBusy => _busy;

  /// True once the splash screen has finished restoring any session.
  bool get isReady => _ready;
  String? get rememberedEmail => _rememberedEmail;

  Future<void> bootstrap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _rememberedEmail = prefs.getString(_kRemember);
      final session = prefs.getString(_kSession);
      if (session != null) _user = await _auth.restoreSession(session);
    } catch (_) {
      // Storage unavailable: start signed out.
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> login(String email, String password,
      {bool remember = false}) async {
    await _run(() async {
      _user = await _auth.signIn(email, password);
      await _persist(remember ? _user!.email : null);
    });
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    await _run(() async {
      _user = await _auth.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
      );
    });
  }

  Future<void> sendPasswordReset(String email) =>
      _run(() => _auth.sendPasswordReset(email));

  Future<void> updateProfile({
    required String fullName,
    required String phone,
    required String address,
  }) async {
    final current = _user;
    if (current == null) return;
    await _run(() async {
      _user = await _api.updateProfile(
        current.copyWith(fullName: fullName, phone: phone, address: address),
      );
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kSession);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _persist(String? rememberEmail) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (rememberEmail != null) {
        await prefs.setString(_kSession, rememberEmail);
        await prefs.setString(_kRemember, rememberEmail);
        _rememberedEmail = rememberEmail;
      } else {
        await prefs.remove(_kSession);
        await prefs.remove(_kRemember);
        _rememberedEmail = null;
      }
    } catch (_) {}
  }

  Future<void> _run(Future<void> Function() body) async {
    _busy = true;
    notifyListeners();
    try {
      await body();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
