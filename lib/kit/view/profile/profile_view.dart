import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/profile_avatar.dart';
import '../../common_widget/round_button.dart';
import '../../common_widget/setting_row.dart';
import '../../common_widget/title_subtitle_cell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:animated_toggle_switch/animated_toggle_switch.dart';

import '../../../data/api_service.dart';
import '../../../data/profile_extras.dart';
import '../../../data/session.dart';
import '../../../data/user_profile.dart';
import '../../../features/notifications/push_service.dart';
import '../home/activity_tracker_view.dart';
import 'profile_pages.dart';
import '../admin/admin_area_view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  Future<int?>? _week; // số ngày có tập trong tuần này

  @override
  void initState() {
    super.initState();
    ProfileExtras.load();
    _week = _weekDays();
  }

  Future<int?> _weekDays() async {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
      final days = {
        for (final g in await ApiService.getWorkouts())
          if (g.completedAt != null && !g.completedAt!.isBefore(start))
            DateTime(g.completedAt!.year, g.completedAt!.month, g.completedAt!.day)
      };
      return days.length;
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickGoal() async {
    final l = context.l10n;
    final n = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: TColor.white,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 1; i <= 7; i++)
            ListTile(
              title: Text(l.profDaysPerWeek(i), style: TextStyle(color: TColor.black, fontSize: 14)),
              trailing: i == ProfileExtras.weeklyGoal.value ? Icon(LucideIcons.check, color: TColor.primaryColor1) : null,
              onTap: () => Navigator.pop(context, i),
            ),
        ]),
      ),
    );
    if (n != null) await ProfileExtras.setWeeklyGoal(n);
  }

  Widget _guestBanner() {
    final l = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(LucideIcons.info, size: 18, color: TColor.primaryColor1),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.profGuestBanner, style: TextStyle(color: TColor.black, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(l.profGuestBannerDesc, style: TextStyle(color: TColor.gray, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _goalCard() {
    final l = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: ProfileExtras.weeklyGoal,
      builder: (context, goal, _) => FutureBuilder<int?>(
        future: _week,
        builder: (context, snap) {
          final done = snap.data ?? 0;
          return InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: _pickGoal,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: TColor.card, borderRadius: BorderRadius.circular(15), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(l.profWeeklyGoal, style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w700))),
                  Text(l.profDaysPerWeek(goal), style: TextStyle(color: TColor.gray, fontSize: 12)),
                  const SizedBox(width: 6),
                  Icon(LucideIcons.pencil, size: 14, color: TColor.gray),
                ]),
                const SizedBox(height: 8),
                Text(snap.data == null && snap.connectionState == ConnectionState.done ? '-' : l.profWeekProgress(done, goal),
                    style: TextStyle(color: TColor.gray, fontSize: 12)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (done / goal).clamp(0, 1).toDouble(),
                  minHeight: 6,
                  color: TColor.primaryColor1,
                  backgroundColor: TColor.lightGray,
                  borderRadius: BorderRadius.circular(3),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }

  void _go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  Widget _page(String tag) => switch (tag) {
        '1' => const EditProfileView(),
        '2' => const AchievementsView(),
        '3' => const ActivityHistoryView(),
        '4' => const ActivityTrackerView(),
        '8' => const WeightProgressView(),
        '5' => const ContactView(),
        '6' => const PrivacyView(),
        _ => const SettingsView(),
      };

  Future<void> _setNotif(UserProfile p, bool on) async {
    await ProfileStore.save(p.copyWith(notifications: on));
    await PushService.setEnabled(on);
  }

  String _goalLabel(String g) {
    final l = context.l10n;
    return switch (g) {
      'lose_fat' => l.profGoalLose,
      'build_muscle' => l.profGoalMuscle,
      'stay_fit' => l.profGoalFit,
      _ => l.profNotSet,
    };
  }

  List get accountArr => [
    {"image": "assets/kit/img/p_personal.png", "name": context.l10n.kitProfilePersonal, "tag": "1"},
    {"image": "assets/kit/img/p_achi.png", "name": context.l10n.kitProfileAchievement, "tag": "2"},
    {
      "image": "assets/kit/img/p_activity.png",
      "name": context.l10n.kitProfileActivityHistory,
      "tag": "3"
    },
    {
      "image": "assets/kit/img/p_workout.png",
      "name": context.l10n.kitProfileWorkoutProgress,
      "tag": "4"
    },
    {"image": "assets/kit/img/p_workout.png", "name": context.l10n.profWeightProgress, "tag": "8"},
  ];

  List get otherArr => [
    {"image": "assets/kit/img/p_contact.png", "name": context.l10n.kitProfileContact, "tag": "5"},
    {"image": "assets/kit/img/p_privacy.png", "name": context.l10n.kitProfilePrivacy, "tag": "6"},
    {"image": "assets/kit/img/p_setting.png", "name": context.l10n.kitProfileSetting, "tag": "7"},
  ];
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<UserProfile>(
        valueListenable: ProfileStore.profile,
        builder: (context, p, _) => _build(context, p),
      );

  Widget _build(BuildContext context, UserProfile p) {
    final age = p.ageAt(DateTime.now());
    String num(double? v, String unit) => v == null ? '-' : '${v == v.roundToDouble() ? v.round() : v}$unit';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        leadingWidth: 0,
        title: Text(
          context.l10n.kitTabProfile,
          style: TextStyle(
              color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          InkWell(
            onTap: () => _go(const SettingsView()),
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: TColor.lightGray,
                  borderRadius: BorderRadius.circular(10)),
              child: Image.asset(
                "assets/kit/img/more_btn.png",
                width: 15,
                height: 15,
                fit: BoxFit.contain,
              ),
            ),
          )
        ],
      ),
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (Session.isGuest) _guestBanner(),
              Row(
                children: [
                  ProfileAvatar(path: p.avatarPath),
                  const SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name.isEmpty ? context.l10n.profNoName : p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: TColor.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _goalLabel(p.goal) + (p.bmi == null ? '' : '  -  ${context.l10n.profBmi(p.bmi!.toStringAsFixed(1))}'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: TColor.gray,
                            fontSize: 12,
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 70,
                    height: 25,
                    child: RoundButton(
                      title: context.l10n.kitProfileEdit,
                      type: RoundButtonType.bgGradient,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      onPressed: () => _go(const EditProfileView()),
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                children: [
                  Expanded(
                    child: TitleSubtitleCell(
                      title: num(p.heightCm, "cm"),
                      subtitle: context.l10n.kitProfileHeight,
                    ),
                  ),
                  SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: TitleSubtitleCell(
                      title: num(p.weightKg, "kg"),
                      subtitle: context.l10n.kitProfileWeight,
                    ),
                  ),
                  SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: TitleSubtitleCell(
                      title: age == null ? "-" : "$age",
                      subtitle: context.l10n.kitProfileAge,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 25,
              ),
              _goalCard(),
              if (Session.isAdmin) ...[
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(color: TColor.card, borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    leading: Icon(Icons.admin_panel_settings, color: TColor.primaryColor1),
                    title: Text('Admin workspace', style: TextStyle(color: TColor.black, fontWeight: FontWeight.w600)),
                    subtitle: Text('Quản lý và tùy chỉnh khu vực quản trị', style: TextStyle(color: TColor.gray, fontSize: 12)),
                    trailing: Icon(Icons.chevron_right, color: TColor.gray),
                    onTap: () => _go(const AdminAreaView()),
                  ),
                ),
              ],
              const SizedBox(
                height: 25,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                decoration: BoxDecoration(
                    color: TColor.card,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 2)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.kitProfileAccount,
                      style: TextStyle(
                        color: TColor.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: accountArr.length,
                      itemBuilder: (context, index) {
                        var iObj = accountArr[index] as Map? ?? {};
                        return SettingRow(
                          icon: iObj["image"].toString(),
                          title: iObj["name"].toString(),
                          onPressed: () => _go(_page(iObj["tag"].toString())),
                        );
                      },
                    )
                  ],
                ),
              ),
              const SizedBox(
                height: 25,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                decoration: BoxDecoration(
                    color: TColor.card,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 2)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.kitProfileNotification,
                      style: TextStyle(
                        color: TColor.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    SizedBox(
                      height: 30,
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset("assets/kit/img/p_notification.png",
                                height: 15, width: 15, fit: BoxFit.contain),
                            const SizedBox(
                              width: 15,
                            ),
                            Expanded(
                              child: Text(
                                context.l10n.kitProfilePopup,
                                style: TextStyle(
                                  color: TColor.black,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            CustomAnimatedToggleSwitch<bool>(
                              current: p.notifications,
                              values: [false, true],
                              dif: 0.0,
                              indicatorSize: Size.square(30.0),
                              animationDuration:
                                  const Duration(milliseconds: 200),
                              animationCurve: Curves.linear,
                              onChanged: (b) => _setNotif(p, b),
                              iconBuilder: (context, local, global) {
                                return const SizedBox();
                              },
                              defaultCursor: SystemMouseCursors.click,
                              onTap: () => _setNotif(p, !p.notifications),
                              iconsTappable: false,
                              wrapperBuilder: (context, global, child) {
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned(
                                        left: 10.0,
                                        right: 10.0,
                                        
                                        height: 30.0,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                             gradient: LinearGradient(
                                                colors: TColor.secondaryG),
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(50.0)),
                                          ),
                                        )),
                                    child,
                                  ],
                                );
                              },
                              foregroundIndicatorBuilder: (context, global) {
                                return SizedBox.fromSize(
                                  size: const Size(10, 10),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: TColor.white,
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(50.0)),
                                      boxShadow: const [
                                        BoxShadow(
                                            color: Colors.black38,
                                            spreadRadius: 0.05,
                                            blurRadius: 1.1,
                                            offset: Offset(0.0, 0.8))
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ]),
                    )
                  ],
                ),
              ),
              const SizedBox(
                height: 25,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                decoration: BoxDecoration(
                    color: TColor.card,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 2)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.kitProfileOther,
                      style: TextStyle(
                        color: TColor.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: otherArr.length,
                      itemBuilder: (context, index) {
                        var iObj = otherArr[index] as Map? ?? {};
                        return SettingRow(
                          icon: iObj["image"].toString(),
                          title: iObj["name"].toString(),
                          onPressed: () => _go(_page(iObj["tag"].toString())),
                        );
                      },
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
