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

  Future<void> _login() async {
    final l = context.l10n;
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) return showSnack(context, l.authFillAll);
    if (!isValidEmail(_email.text)) return showSnack(context, l.authInvalidEmail);
    setState(() => _busy = true);
    try {
      await Session.signIn(_email.text.trim(), _pass.text);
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
