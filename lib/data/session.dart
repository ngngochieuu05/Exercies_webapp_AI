import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_profile.dart';
import 'personal_plan.dart';

/// Màn gốc của app theo trạng thái tài khoản.
enum AppStage { intro, signedOut, needsProfile, needsPlan, ready }

/// Lý do đăng ký/đăng nhập thất bại, để UI hiện câu tiếng Việt/Anh phù hợp.
enum AuthError { notConfigured, invalidCredentials, emailTaken, confirmEmail, network, other }

class AuthException2 implements Exception {
  final AuthError code;
  final String? detail;
  const AuthException2(this.code, [this.detail]);
  @override
  String toString() => 'AuthException2($code, $detail)';
}

/// Phiên người dùng: tài khoản Supabase (email/mật khẩu) hoặc khách (`guest-<id>`, chỉ trên máy).
/// Khóa Supabase lấy từ --dart-define (xem app_config.example.json); thiếu khóa thì chỉ dùng được chế độ khách.
class Session {
  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const _kIntro = 'intro_seen', _kGuest = 'guest_id', _kGuestOn = 'guest_active';

  static bool get configured => _url.isNotEmpty && _anonKey.isNotEmpty;
  static final stage = ValueNotifier<AppStage>(AppStage.intro);

  static bool _introSeen = false;
  static String? _guestId; // giữ lại sau khi thoát để lần sau dùng thử lại thấy dữ liệu cũ
  static bool _guestOn = false;
  static StreamSubscription<AuthState>? _sub;

  static User? get _user => configured ? Supabase.instance.client.auth.currentUser : null;
  static String? get email => _user?.email;
  static bool get isGuest => _user == null && _guestOn && _guestId != null;

  /// id dùng cho dữ liệu tập/hồ sơ; null khi chưa đăng nhập.
  static String? get userId => _user?.id ?? (isGuest ? _guestId : null);

  /// Access token để gửi kèm `Authorization: Bearer` (null với khách).
  static String? get accessToken =>
      configured ? Supabase.instance.client.auth.currentSession?.accessToken : null;

  static Future<void> init() async {
    try {
      final p = await SharedPreferences.getInstance();
      _introSeen = p.getBool(_kIntro) ?? false;
      _guestId = p.getString(_kGuest);
      _guestOn = p.getBool(_kGuestOn) ?? false;
    } catch (_) {}
    if (configured) {
      try {
        await Supabase.initialize(url: _url, publishableKey: _anonKey);
        _sub = Supabase.instance.client.auth.onAuthStateChange.listen((_) => _onUserChanged());
      } catch (e) {
        debugPrint('Khởi tạo Supabase thất bại: $e');
      }
    }
    await PersonalPlanStore.load(userId);
    await ProfileStore.load(userId);
    ProfileStore.profile.addListener(_recompute);
    _recompute();
  }

  static Future<void> _onUserChanged() async {
    await PersonalPlanStore.load(userId);
    await ProfileStore.load(userId);
    _recompute();
  }

  static void refreshPlanStage() => _recompute();

  static void _recompute() {
    stage.value = !_introSeen
        ? AppStage.intro
        : userId == null
            ? AppStage.signedOut
            : !ProfileStore.profile.value.isComplete
                ? AppStage.needsProfile
                : PersonalPlanStore.setupDone
                    ? AppStage.ready
                    : AppStage.needsPlan;
  }

  static Future<void> finishIntro() async {
    _introSeen = true;
    try {
      await (await SharedPreferences.getInstance()).setBool(_kIntro, true);
    } catch (_) {}
    _recompute();
  }

  /// Nút quay lại ở màn Đăng ký gốc: xem lại phần giới thiệu.
  static Future<void> backToIntro() async {
    _introSeen = false;
    try {
      await (await SharedPreferences.getInstance()).setBool(_kIntro, false);
    } catch (_) {}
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

  /// Đăng ký; ném [AuthException2.confirmEmail] nếu Supabase yêu cầu xác nhận email trước khi đăng nhập.
  static Future<void> signUp(String email, String password, String name) async {
    if (!configured) throw const AuthException2(AuthError.notConfigured);
    try {
      final res = await Supabase.instance.client.auth
          .signUp(email: email, password: password, data: {'name': name});
      if (res.session == null) throw const AuthException2(AuthError.confirmEmail);
      // Hồ sơ mới: ghi sẵn tên để các bước sau dùng.
      await ProfileStore.load(userId);
      if (name.isNotEmpty) await ProfileStore.save(ProfileStore.profile.value.copyWith(name: name));
    } on AuthException2 {
      rethrow;
    } on AuthException catch (e) {
      throw _map(e);
    } catch (e) {
      throw AuthException2(AuthError.network, '$e');
    }
  }

  static Future<void> signIn(String email, String password) async {
    if (!configured) throw const AuthException2(AuthError.notConfigured);
    try {
      await Supabase.instance.client.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      throw _map(e);
    } catch (e) {
      throw AuthException2(AuthError.network, '$e');
    }
  }

  /// Thoát tài khoản (hoặc thoát chế độ khách). Dữ liệu khách trên máy vẫn giữ để lần sau dùng lại.
  static Future<void> signOut() async {
    if (_user != null) {
      try {
        await Supabase.instance.client.auth.signOut();
      } catch (_) {}
    }
    _guestOn = false;
    try {
      await (await SharedPreferences.getInstance()).setBool(_kGuestOn, false);
    } catch (_) {}
    await _onUserChanged();
  }

  static AuthException2 _map(AuthException e) {
    final m = e.message.toLowerCase();
    if (e.code == 'invalid_credentials' || m.contains('invalid login')) {
      return AuthException2(AuthError.invalidCredentials, e.message);
    }
    if (e.code == 'user_already_exists' || m.contains('already registered')) {
      return AuthException2(AuthError.emailTaken, e.message);
    }
    if (e.code == 'email_not_confirmed' || m.contains('not confirmed')) {
      return AuthException2(AuthError.confirmEmail, e.message);
    }
    return AuthException2(AuthError.other, e.message);
  }

  @visibleForTesting
  static void dispose() => _sub?.cancel();
}
