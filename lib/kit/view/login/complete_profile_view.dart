import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:exercies_app_vlm/kit/view/login/what_your_goal_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../common_widget/round_button.dart';
import '../../common_widget/round_textfield.dart';
import '../../../data/user_profile.dart';
import 'auth_common.dart';

class CompleteProfileView extends StatefulWidget {
  const CompleteProfileView({super.key});

  @override
  State<CompleteProfileView> createState() => _CompleteProfileViewState();
}

class _CompleteProfileViewState extends State<CompleteProfileView> {
  final txtDate = TextEditingController(), txtWeight = TextEditingController(), txtHeight = TextEditingController();
  String? _gender;
  DateTime? _dob;

  @override
  void initState() {
    super.initState();
    final p = ProfileStore.profile.value;
    if (p.gender.isNotEmpty) _gender = p.gender;
    if (p.weightKg != null) txtWeight.text = _fmt(p.weightKg!);
    if (p.heightCm != null) txtHeight.text = _fmt(p.heightCm!);
    if (p.birthYear != null) txtDate.text = '${p.birthYear}';
  }

  static String _fmt(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

  @override
  void dispose() {
    for (final c in [txtDate, txtWeight, txtHeight]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (d == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    setState(() {
      _dob = d;
      txtDate.text = '${two(d.day)}/${two(d.month)}/${d.year}';
    });
  }

  Future<void> _next() async {
    final l = context.l10n;
    double? num(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));
    final w = num(txtWeight), h = num(txtHeight);
    final year = _dob?.year ?? int.tryParse(txtDate.text.trim());
    if (_gender == null || year == null || w == null || h == null) return showSnack(context, l.authFillAll);
    if (h < 50 || h > 250) return showSnack(context, l.profErrHeight);
    if (w < 20 || w > 400) return showSnack(context, l.profErrWeight);
    if (year < 1900 || year > DateTime.now().year) return showSnack(context, l.profErrYear);
    await ProfileStore.save(
      ProfileStore.profile.value.copyWith(gender: _gender, birthYear: year, weightKg: w, heightCm: h),
    );
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (context) => const WhatYourGoalView()));
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                Image.asset(
                  "assets/kit/img/complete_profile.png",
                  width: media.width,
                  fit: BoxFit.fitWidth,
                ),
                SizedBox(
                  height: media.width * 0.05,
                ),
                Text(
                  context.l10n.kitAuthCompleteTitle,
                  style: TextStyle(
                      color: TColor.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w700),
                ),
                Text(
                  context.l10n.kitAuthCompleteSub,
                  style: TextStyle(color: TColor.gray, fontSize: 12),
                ),
                SizedBox(
                  height: media.width * 0.05,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Column(
                    children: [
                      Container(
                          decoration: BoxDecoration(
                              color: TColor.lightGray,
                              borderRadius: BorderRadius.circular(15)),
                          child: Row(
                            children: [
                              Container(
                                  alignment: Alignment.center,
                                  width: 50,
                                  height: 50,
                                  padding: const EdgeInsets.symmetric(horizontal: 15),
                                  
                                  child: Image.asset(
                                    "assets/kit/img/gender.png",
                                    width: 20,
                                    height: 20,
                                    fit: BoxFit.contain,
                                    color: TColor.gray,
                                  )),
                            
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _gender,
                                    items: {'male': context.l10n.kitAuthMale, 'female': context.l10n.kitAuthFemale, 'other': context.l10n.profOther}
                                        .entries
                                        .map((e) => DropdownMenuItem(
                                              value: e.key,
                                              child: Text(
                                                e.value,
                                                style: TextStyle(color: TColor.gray, fontSize: 14),
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (value) => setState(() => _gender = value),
                                    isExpanded: true,
                                    hint: Text(
                                      context.l10n.kitAuthChooseGender,
                                      style: TextStyle(
                                          color: TColor.gray, fontSize: 12),
                                    ),
                                  ),
                                ),
                              ),

                             const SizedBox(width: 8,)

                            ],
                          ),),
                      SizedBox(
                        height: media.width * 0.04,
                      ),
                      RoundTextField(
                        controller: txtDate,
                        hitText: context.l10n.kitAuthDob,
                        icon: "assets/kit/img/date.png",
                        readOnly: true,
                        onTap: _pickDob,
                      ),
                      SizedBox(
                        height: media.width * 0.04,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RoundTextField(
                              controller: txtWeight,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              hitText: context.l10n.kitAuthWeight,
                              icon: "assets/kit/img/weight.png",
                            ),
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Container(
                            width: 50,
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: TColor.secondaryG,
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              context.l10n.kitAuthKg,
                              style:
                                  TextStyle(color: TColor.white, fontSize: 12),
                            ),
                          )
                        ],
                      ),
                      SizedBox(
                        height: media.width * 0.04,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RoundTextField(
                              controller: txtHeight,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              hitText: context.l10n.kitAuthHeight,
                              icon: "assets/kit/img/hight.png",
                            ),
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Container(
                            width: 50,
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: TColor.secondaryG,
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              context.l10n.kitAuthCm,
                              style:
                                  TextStyle(color: TColor.white, fontSize: 12),
                            ),
                          )
                        ],
                      ),
                      SizedBox(
                        height: media.width * 0.07,
                      ),
                      RoundButton(
                          title: context.l10n.kitAuthNext,
                          onPressed: _next),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
