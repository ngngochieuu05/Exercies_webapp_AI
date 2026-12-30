import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config.dart';
import 'user_profile.dart';
import 'personal_plan.dart';

enum AppStage { intro, signedOut, needsProfile, needsPlan, ready }
enum AuthError { notConfigured, invalidCredentials, emailTaken, confirmEmail, network, other }

class AuthException2 implements Exception {
  final AuthError code;
  final String? detail;
  const AuthException2(this.code, [this.detail]);
  @override
  String toString() => 'AuthException2($code, $detail)';
}

/// Java API account or a local guest account. The bearer token stays in secure storage.
class Session {
  static const _storage = FlutterSecureStorage();
  static const _kIntro = 'intro_seen', _kGuest = 'guest_id', _kGuestOn = 'guest_active';
  static const _kToken = 'api_access_token', _kUser = 'api_user_id', _kEmail = 'api_email', _kReset = 'api_reset_required', _kRole = 'api_role';
  static bool get configured => apiBaseUrl.isNotEmpty;
  static final stage = ValueNotifier<AppStage>(AppStage.intro);

  static bool _introSeen = false;
  static String? _guestId;
  static bool _guestOn = false;
  static String? _token, _userId, _email, _role;
  static String get role => _role ?? 'USER';
  static bool get isAdmin => _role == 'ADMIN';
  static bool _resetRequired = false;
  static bool get resetRequired => _resetRequired;
  static String? get email => _email;
  static bool get isGuest => _userId == null && _guestOn && _guestId != null;
  static String? get userId => _userId ?? (isGuest ? _guestId : null);
  static String? get accessToken => _token;

  static Future<void> init() async {
    try {
      final p = await SharedPreferences.getInstance();
      _introSeen = p.getBool(_kIntro) ?? false;
      _guestId = p.getString(_kGuest);
      _guestOn = p.getBool(_kGuestOn) ?? false;
      _token = await _storage.read(key: _kToken);
      _userId = await _storage.read(key: _kUser);
      _email = await _storage.read(key: _kEmail);
      _role = await _storage.read(key: _kRole) ?? 'USER';
      _resetRequired = await _storage.read(key: _kReset) == 'true';
      if (_token == null || _userId == null) {
        _token = null; _userId = null; _email = null; _role = null; _resetRequired = false;
      }
    } catch (e) {
      debugPrint('Không đọc được phiên đăng nhập: $e');
    }
    if (!_resetRequired) {
      await PersonalPlanStore.load(userId);
      await ProfileStore.load(userId);
    }
    ProfileStore.profile.addListener(_recompute);
    _recompute();
  }

  static Future<void> _onUserChanged() async {
    if (!_resetRequired) {
      await PersonalPlanStore.load(userId);
      await ProfileStore.load(userId);
    }
    _recompute();
  }

  static void refreshPlanStage() => _recompute();
  static void _recompute() {
    stage.value = !_introSeen
        ? AppStage.intro
        : userId == null || _resetRequired
            ? AppStage.signedOut
            : isAdmin
                ? AppStage.ready
                : !ProfileStore.profile.value.isComplete
                    ? AppStage.needsProfile
                    : PersonalPlanStore.setupDone ? AppStage.ready : AppStage.needsPlan;
  }

  static Future<void> finishIntro() async {
    _introSeen = true;
    try { await (await SharedPreferences.getInstance()).setBool(_kIntro, true); } catch (_) {}
    _recompute();
  }

  static Future<void> backToIntro() async {
    _introSeen = false;
    try { await (await SharedPreferences.getInstance()).setBool(_kIntro, false); } catch (_) {}
    _recompute();
  }

  static Future<void> continueAsGuest() async {
    final r = Random.secure();
    _guestId ??= 'guest-${List.generate(16, (_) => r.nextInt(16).toRadixString(16)).join()}';
    _guestOn = true;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kGuest, _guestId!);
      await p.setBool(_kGuestOn, true);
    } catch (_) {}
    await _onUserChanged();
  }

  static Future<void> _authenticate(String route, String email, String password, [String? name]) async {
    if (!configured) throw const AuthException2(AuthError.notConfigured);
    http.Response response;
    try {
      response = await http.post(Uri.parse('$apiBaseUrl/auth/$route'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password, 'name': ?name}))
          .timeout(const Duration(seconds: 20));
    } catch (e) { throw AuthException2(AuthError.network, '$e'); }
    if (response.statusCode == 401) throw const AuthException2(AuthError.invalidCredentials);
    if (response.statusCode == 409) throw const AuthException2(AuthError.emailTaken);
    if (response.statusCode >= 400) throw AuthException2(AuthError.other, 'HTTP ${response.statusCode}');
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    _token = data['access_token'] as String;
    _userId = data['user_id'] as String;
    _email = data['email'] as String;
    _role = (data['role'] as String? ?? 'USER').toUpperCase();
    _resetRequired = data['reset_required'] == true;
    _guestOn = false;
    await _storage.write(key: _kToken, value: _token);
    await _storage.write(key: _kUser, value: _userId);
    await _storage.write(key: _kEmail, value: _email);
    await _storage.write(key: _kRole, value: _role);
    await _storage.write(key: _kReset, value: '$_resetRequired');
    await _onUserChanged();
  }

  static Future<void> signUp(String email, String password, String name) async {
    await _authenticate('signup', email, password, name);
    if (name.isNotEmpty) await ProfileStore.save(ProfileStore.profile.value.copyWith(name: name));
  }

  static Future<void> signIn(String email, String password) =>
      _authenticate('signin', email, password);

  static Future<void> changePassword(String currentPassword, String newPassword) async {
    if (_token == null) throw const AuthException2(AuthError.invalidCredentials);
    final response = await http.post(Uri.parse('$apiBaseUrl/auth/change-password'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $_token'},
        body: jsonEncode({'currentPassword': currentPassword, 'newPassword': newPassword}))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 401) throw const AuthException2(AuthError.invalidCredentials);
    if (response.statusCode >= 400) throw AuthException2(AuthError.other, 'HTTP ${response.statusCode}');
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    _token = data['access_token'] as String;
    _resetRequired = false;
    await _storage.write(key: _kToken, value: _token);
    await _storage.write(key: _kReset, value: 'false');
    await _onUserChanged();
  }

  static Future<void> signOut() async {
    final token = _token;
    if (token != null) {
      try {
        await http.post(Uri.parse('$apiBaseUrl/auth/signout'),
            headers: {'Authorization': 'Bearer $token'}).timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
    _token = null; _userId = null; _email = null; _role = null; _guestOn = false; _resetRequired = false;
    if (token != null) {
      await _storage.delete(key: _kToken);
      await _storage.delete(key: _kUser);
      await _storage.delete(key: _kEmail);
      await _storage.delete(key: _kRole);
      await _storage.delete(key: _kReset);
    }
    try { await (await SharedPreferences.getInstance()).setBool(_kGuestOn, false); } catch (_) {}
    await _onUserChanged();
  }

  @visibleForTesting
  static void dispose() {}
}
