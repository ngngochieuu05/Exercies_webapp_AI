import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:exercies_app_vlm/kit/common_widget/round_button.dart';
import 'package:exercies_app_vlm/kit/common_widget/round_textfield.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/session.dart';
import 'auth_common.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _email = TextEditingController(), _pass = TextEditingController();
  bool _hide = true, _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<bool> _resetPassword(String oldPassword) async {
    final l = context.l10n;
    String t(String vi, String en) => appLang == 'vi' ? vi : en;
    final next = TextEditingController(), confirm = TextEditingController();
    String? error;
    bool saving = false;
    try {
      return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, update) => AlertDialog(
            title: Text(t('Đặt mật khẩu mới', 'Set a new password')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t('Tài khoản đã được chuyển. Hãy đặt mật khẩu mới để tiếp tục.', 'Your account was moved. Enter a new password to continue.')),
                TextField(controller: next, obscureText: true,
                    decoration: InputDecoration(labelText: t('Mật khẩu mới', 'New password'))),
                TextField(controller: confirm, obscureText: true,
                    decoration: InputDecoration(labelText: t('Nhập lại mật khẩu mới', 'Confirm new password'))),
                if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialogContext, false),
                child: Text(t('Hủy', 'Cancel')),
              ),
              TextButton(
                onPressed: saving ? null : () async {
                  if (next.text.length < 8 || next.text != confirm.text) {
                    update(() => error = t('Hai mật khẩu phải khớp và có ít nhất 8 ký tự.', 'Passwords must match and contain at least 8 characters.'));
                    return;
                  }
                  update(() { saving = true; error = null; });
                  try {
                    await Session.changePassword(oldPassword, next.text);
                    if (dialogContext.mounted) Navigator.pop(dialogContext, true);
                  } catch (e) {
                    if (dialogContext.mounted) update(() {
                      saving = false;
                      error = authErrorText(l, e);
                    });
                  }
                },
                child: Text(t('Lưu mật khẩu', 'Save password')),
              ),
            ],
          ),
        ),
      ) ?? false;
    } finally {
      next.dispose();
      confirm.dispose();
    }
  }

  Future<void> _login() async {
    final l = context.l10n;
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) return showSnack(context, l.authFillAll);
    if (!isValidEmail(_email.text)) return showSnack(context, l.authInvalidEmail);
    setState(() => _busy = true);
    try {
      await Session.signIn(_email.text.trim(), _pass.text);
      if (Session.resetRequired) {
        if (!mounted || !await _resetPassword(_pass.text)) {
          await Session.signOut();
          return;
        }
      }
      if (mounted) goRoot(context); // AuthGate: thiếu hồ sơ -> nhập số đo, đủ rồi -> trang chủ
    } on AuthException2 catch (e) {
      if (mounted) showSnack(context, authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Container(
            height: media.height * 0.9,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const AuthTopBar(),
                Text(
                  context.l10n.kitAuthHey,
                  style: TextStyle(color: TColor.gray, fontSize: 16),
                ),
                Text(
                  context.l10n.kitAuthWelcomeBack,
                  style: TextStyle(color: TColor.black, fontSize: 20, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: media.width * 0.09),
                RoundTextField(
                  controller: _email,
                  hitText: context.l10n.kitAuthEmail,
                  icon: "assets/kit/img/email.png",
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: media.width * 0.04),
                RoundTextField(
                  controller: _pass,
                  hitText: context.l10n.kitAuthPassword,
                  icon: "assets/kit/img/lock.png",
                  obscureText: _hide,
                  rigtIcon: PasswordEye(onTap: () => setState(() => _hide = !_hide)),
                ),
                const Spacer(),
                RoundButton(
                  title: _busy ? '...' : context.l10n.kitAuthLogin,
                  onPressed: _busy ? () {} : _login,
                ),
                SizedBox(height: media.width * 0.04),
                Row(
                  children: [
                    Expanded(child: Container(height: 1, color: TColor.gray.withOpacity(0.5))),
                    Text(context.l10n.kitAuthOr, style: TextStyle(color: TColor.black, fontSize: 12)),
                    Expanded(child: Container(height: 1, color: TColor.gray.withOpacity(0.5))),
                  ],
                ),
                const GuestButton(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.kitAuthNoAccount,
                        style: TextStyle(color: TColor.black, fontSize: 14),
                      ),
                      Text(
                        context.l10n.kitAuthRegister,
                        style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w700),
                      )
                    ],
                  ),
                ),
                SizedBox(height: media.width * 0.04),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
