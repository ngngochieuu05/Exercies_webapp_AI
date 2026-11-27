import 'package:material_ui/material_ui.dart';

import '../../../core/locale_mode.dart';
import '../../../data/session.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/colo_extension.dart';

/// Màn gốc (do AuthGate chọn theo Session.stage) đã đổi: bỏ các màn đã push để lộ màn gốc mới.
void goRoot(BuildContext context) => Navigator.of(context).popUntil((r) => r.isFirst);

void showSnack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

String authErrorText(AppLocalizations l, Object e) => switch (e) {
      AuthException2(code: AuthError.notConfigured) => l.authNotConfigured,
      AuthException2(code: AuthError.invalidCredentials) => l.authInvalidCredentials,
      AuthException2(code: AuthError.emailTaken) => l.authEmailTaken,
      AuthException2(code: AuthError.confirmEmail) => l.authConfirmEmail,
      AuthException2(code: AuthError.network) => l.authNetwork,
      AuthException2(:final detail) => detail ?? l.authFailed,
      _ => l.authFailed,
    };

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
bool isValidEmail(String s) => _emailRe.hasMatch(s.trim());

/// Nút "Dùng thử không cần tài khoản" (chế độ khách, dữ liệu chỉ ở máy).
class GuestButton extends StatelessWidget {
  const GuestButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: () async {
          await Session.continueAsGuest();
          if (context.mounted) goRoot(context);
        },
        child: Text(
          context.l10n.authGuest,
          style: TextStyle(color: TColor.gray, fontSize: 13, decoration: TextDecoration.underline),
        ),
      );
}

/// Thanh trên của màn đăng ký/đăng nhập: nút quay lại + chọn ngôn ngữ.
/// Màn gốc không có gì để pop thì quay lại phần giới thiệu.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: TColor.black),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.pop(context) : Session.backToIntro(),
        ),
        const Spacer(),
        ValueListenableBuilder<Locale?>(
          valueListenable: localeMode,
          builder: (context, loc, _) => PopupMenuButton<String>(
            tooltip: l.kitProfileLanguage,
            initialValue: loc?.languageCode ?? 'system',
            onSelected: (v) => setLocaleMode(v == 'system' ? null : Locale(v)),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'system', child: Text(l.kitProfileLangSystem)),
              PopupMenuItem(value: 'vi', child: Text(l.kitProfileLangVi)),
              PopupMenuItem(value: 'en', child: Text(l.kitProfileLangEn)),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.language, size: 20, color: TColor.gray),
                const SizedBox(width: 4),
                Text(
                  Localizations.localeOf(context).languageCode.toUpperCase(),
                  style: TextStyle(color: TColor.gray, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ô mật khẩu có nút hiện/ẩn (icon của kit).
class PasswordEye extends StatelessWidget {
  final VoidCallback onTap;
  const PasswordEye({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        child: Image.asset("assets/kit/img/show_password.png", width: 20, height: 20, color: TColor.gray),
      );
}
