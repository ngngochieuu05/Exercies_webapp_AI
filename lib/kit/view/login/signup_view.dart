import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:exercies_app_vlm/kit/common_widget/round_button.dart';
import 'package:exercies_app_vlm/kit/common_widget/round_textfield.dart';
import 'package:exercies_app_vlm/kit/view/login/login_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/session.dart';
import 'auth_common.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final _first = TextEditingController(), _last = TextEditingController();
  final _email = TextEditingController(), _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool isCheck = false, _hide = true, _hideConfirm = true, _busy = false;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    final l = context.l10n;
    final name = '${_first.text.trim()} ${_last.text.trim()}'.trim();
    if (name.isEmpty || _email.text.trim().isEmpty || _pass.text.isEmpty) return showSnack(context, l.authFillAll);
    if (!isValidEmail(_email.text)) return showSnack(context, l.authInvalidEmail);
    if (_pass.text.length < 6) return showSnack(context, l.authPasswordShort);
    if (_pass.text != _confirm.text) return showSnack(context, l.authPasswordMismatch);
    if (!isCheck) return showSnack(context, l.authAcceptTerms);
    setState(() => _busy = true);
    try {
      await Session.signUp(_email.text.trim(), _pass.text, name);
      if (mounted) goRoot(context); // AuthGate chuyển sang màn nhập hồ sơ
    } on AuthException2 catch (e) {
      if (!mounted) return;
      showSnack(context, authErrorText(l, e));
      if (e.code == AuthError.confirmEmail) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginView()));
      }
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
          child: Padding(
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
                  context.l10n.kitAuthCreate,
                  style: TextStyle(color: TColor.black, fontSize: 20, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: media.width * 0.05),
                RoundTextField(
                  controller: _first,
                  hitText: context.l10n.kitAuthFirstName,
                  icon: "assets/kit/img/user_text.png",
                ),
                SizedBox(height: media.width * 0.04),
                RoundTextField(
                  controller: _last,
                  hitText: context.l10n.kitAuthLastName,
                  icon: "assets/kit/img/user_text.png",
                ),
                SizedBox(height: media.width * 0.04),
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
                SizedBox(height: media.width * 0.04),
                RoundTextField(
                  controller: _confirm,
                  hitText: context.l10n.kitAuthConfirmPassword,
                  icon: "assets/kit/img/lock.png",
                  obscureText: _hideConfirm,
                  rigtIcon: PasswordEye(onTap: () => setState(() => _hideConfirm = !_hideConfirm)),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => isCheck = !isCheck),
                      icon: Icon(
                        isCheck ? Icons.check_box_outlined : Icons.check_box_outline_blank_outlined,
                        color: TColor.gray,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          context.l10n.kitAuthTerms,
                          style: TextStyle(color: TColor.gray, fontSize: 12),
                        ),
                      ),
                    )
                  ],
                ),
                SizedBox(height: media.width * 0.25),
                RoundButton(
                  title: _busy ? '...' : context.l10n.kitAuthRegister,
                  onPressed: _busy ? () {} : _register,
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
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginView()));
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.kitAuthHaveAccount,
                        style: TextStyle(color: TColor.black, fontSize: 14),
                      ),
                      Text(
                        context.l10n.kitAuthLogin,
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
