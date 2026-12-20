import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FitAPP'**
  String get appTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @themeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeTooltip;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTooltip;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get languageSystem;

  /// No description provided for @languageVi.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVi;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @poseError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String poseError(String error);

  /// No description provided for @poseHud.
  ///
  /// In en, this message translates to:
  /// **'Reps: {reps} (bad form: {bad})   Sets: {sets}   Angle: {angle}°'**
  String poseHud(int reps, int bad, int sets, String angle);

  /// No description provided for @endSet.
  ///
  /// In en, this message translates to:
  /// **'End set'**
  String get endSet;

  /// No description provided for @submitResult.
  ///
  /// In en, this message translates to:
  /// **'Submit result'**
  String get submitResult;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Result submitted'**
  String get submitted;

  /// No description provided for @submitFailed.
  ///
  /// In en, this message translates to:
  /// **'Submit failed: {error}'**
  String submitFailed(String error);

  /// No description provided for @poseCameraFront.
  ///
  /// In en, this message translates to:
  /// **'Place the camera facing you head-on'**
  String get poseCameraFront;

  /// No description provided for @poseCameraSide.
  ///
  /// In en, this message translates to:
  /// **'Place the camera at your side (side view)'**
  String get poseCameraSide;

  /// No description provided for @kitWorkAddSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add Schedule'**
  String get kitWorkAddSchedule;

  /// No description provided for @kitWorkTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get kitWorkTime;

  /// No description provided for @kitWorkDetails.
  ///
  /// In en, this message translates to:
  /// **'Details Workout'**
  String get kitWorkDetails;

  /// No description provided for @kitWorkChooseWorkout.
  ///
  /// In en, this message translates to:
  /// **'Choose Workout'**
  String get kitWorkChooseWorkout;

  /// No description provided for @kitWorkUpperbody.
  ///
  /// In en, this message translates to:
  /// **'Upperbody'**
  String get kitWorkUpperbody;

  /// No description provided for @kitWorkDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get kitWorkDifficulty;

  /// No description provided for @kitWorkBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get kitWorkBeginner;

  /// No description provided for @kitWorkCustomReps.
  ///
  /// In en, this message translates to:
  /// **'Custom Repetitions'**
  String get kitWorkCustomReps;

  /// No description provided for @kitWorkCustomWeights.
  ///
  /// In en, this message translates to:
  /// **'Custom Weights'**
  String get kitWorkCustomWeights;

  /// No description provided for @kitWorkSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get kitWorkSave;

  /// No description provided for @kitWorkStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Spread Your Arms'**
  String get kitWorkStep1Title;

  /// No description provided for @kitWorkStep1Detail.
  ///
  /// In en, this message translates to:
  /// **'To make the gestures feel more relaxed, stretch your arms as you start this movement. No bending of hands.'**
  String get kitWorkStep1Detail;

  /// No description provided for @kitWorkStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Rest at The Toe'**
  String get kitWorkStep2Title;

  /// No description provided for @kitWorkStep2Detail.
  ///
  /// In en, this message translates to:
  /// **'The basis of this movement is jumping. Now, what needs to be considered is that you have to use the tips of your feet'**
  String get kitWorkStep2Detail;

  /// No description provided for @kitWorkStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Adjust Foot Movement'**
  String get kitWorkStep3Title;

  /// No description provided for @kitWorkStep3Detail.
  ///
  /// In en, this message translates to:
  /// **'Jumping Jack is not just an ordinary jump. But, you also have to pay close attention to leg movements.'**
  String get kitWorkStep3Detail;

  /// No description provided for @kitWorkStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Clapping Both Hands'**
  String get kitWorkStep4Title;

  /// No description provided for @kitWorkStep4Detail.
  ///
  /// In en, this message translates to:
  /// **'This cannot be taken lightly. You see, without realizing it, the clapping of your hands helps you to keep your rhythm while doing the Jumping Jack'**
  String get kitWorkStep4Detail;

  /// No description provided for @kitWorkEasyCalories.
  ///
  /// In en, this message translates to:
  /// **'Easy | 390 Calories Burn'**
  String get kitWorkEasyCalories;

  /// No description provided for @kitWorkDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Descriptions'**
  String get kitWorkDescriptions;

  /// No description provided for @kitWorkJumpingJackDesc.
  ///
  /// In en, this message translates to:
  /// **'A jumping jack, also known as a star jump and called a side-straddle hop in the US military, is a physical jumping exercise performed by jumping to a position with the legs spread wide A jumping jack, also known as a star jump and called a side-straddle hop in the US military, is a physical jumping exercise performed by jumping to a position with the legs spread wide'**
  String get kitWorkJumpingJackDesc;

  /// No description provided for @kitWorkReadMore.
  ///
  /// In en, this message translates to:
  /// **' Read More ...'**
  String get kitWorkReadMore;

  /// No description provided for @kitWorkReadLess.
  ///
  /// In en, this message translates to:
  /// **' Read Less'**
  String get kitWorkReadLess;

  /// No description provided for @kitWorkHowTo.
  ///
  /// In en, this message translates to:
  /// **'How To Do It'**
  String get kitWorkHowTo;

  /// No description provided for @kitWorkSetsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} Sets'**
  String kitWorkSetsCount(int n);

  /// No description provided for @kitWorkCaloriesBurn.
  ///
  /// In en, this message translates to:
  /// **'{n} Calories Burn'**
  String kitWorkCaloriesBurn(int n);

  /// No description provided for @kitWorkTimes.
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get kitWorkTimes;

  /// No description provided for @kitWorkFullbody.
  ///
  /// In en, this message translates to:
  /// **'Fullbody Workout'**
  String get kitWorkFullbody;

  /// No description provided for @kitWorkUpperbodyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Upperbody Workout'**
  String get kitWorkUpperbodyWorkout;

  /// No description provided for @kitWorkLowerbodyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Lowerbody Workout'**
  String get kitWorkLowerbodyWorkout;

  /// No description provided for @kitWorkAbWorkout.
  ///
  /// In en, this message translates to:
  /// **'Ab Workout'**
  String get kitWorkAbWorkout;

  /// No description provided for @kitWorkTodayTime.
  ///
  /// In en, this message translates to:
  /// **'Today, 03:00pm'**
  String get kitWorkTodayTime;

  /// No description provided for @kitWorkJuneTime.
  ///
  /// In en, this message translates to:
  /// **'June 05, 02:00pm'**
  String get kitWorkJuneTime;

  /// No description provided for @kitWorkBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get kitWorkBarbell;

  /// No description provided for @kitWorkSkippingRope.
  ///
  /// In en, this message translates to:
  /// **'Skipping Rope'**
  String get kitWorkSkippingRope;

  /// No description provided for @kitWorkBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle 1 Liters'**
  String get kitWorkBottle;

  /// No description provided for @kitWorkSetN.
  ///
  /// In en, this message translates to:
  /// **'Set {n}'**
  String kitWorkSetN(int n);

  /// No description provided for @kitWorkWarmUp.
  ///
  /// In en, this message translates to:
  /// **'Warm Up'**
  String get kitWorkWarmUp;

  /// No description provided for @kitWorkJumpingJack.
  ///
  /// In en, this message translates to:
  /// **'Jumping Jack'**
  String get kitWorkJumpingJack;

  /// No description provided for @kitWorkSkipping.
  ///
  /// In en, this message translates to:
  /// **'Skipping'**
  String get kitWorkSkipping;

  /// No description provided for @kitWorkSquats.
  ///
  /// In en, this message translates to:
  /// **'Squats'**
  String get kitWorkSquats;

  /// No description provided for @kitWorkArmRaises.
  ///
  /// In en, this message translates to:
  /// **'Arm Raises'**
  String get kitWorkArmRaises;

  /// No description provided for @kitWorkRestDrink.
  ///
  /// In en, this message translates to:
  /// **'Rest and Drink'**
  String get kitWorkRestDrink;

  /// No description provided for @kitWorkScheduleWorkout.
  ///
  /// In en, this message translates to:
  /// **'Schedule Workout'**
  String get kitWorkScheduleWorkout;

  /// No description provided for @kitWorkYoullNeed.
  ///
  /// In en, this message translates to:
  /// **'You\'ll Need'**
  String get kitWorkYoullNeed;

  /// No description provided for @kitWorkItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} Items'**
  String kitWorkItemsCount(int n);

  /// No description provided for @kitWorkExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get kitWorkExercises;

  /// No description provided for @kitWorkStartWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start Workout'**
  String get kitWorkStartWorkout;

  /// No description provided for @kitWorkExercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{n} Exercises'**
  String kitWorkExercisesCount(int n);

  /// No description provided for @kitWorkMinsShort.
  ///
  /// In en, this message translates to:
  /// **'{n}mins'**
  String kitWorkMinsShort(int n);

  /// No description provided for @kitWorkTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Tracker'**
  String get kitWorkTrackerTitle;

  /// No description provided for @kitWorkMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} mins ago'**
  String kitWorkMinsAgo(int n);

  /// No description provided for @kitWorkDailySchedule.
  ///
  /// In en, this message translates to:
  /// **'Daily Workout Schedule'**
  String get kitWorkDailySchedule;

  /// No description provided for @kitWorkCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get kitWorkCheck;

  /// No description provided for @kitWorkUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Workout'**
  String get kitWorkUpcoming;

  /// No description provided for @kitWorkSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See More'**
  String get kitWorkSeeMore;

  /// No description provided for @kitWorkWhatTrain.
  ///
  /// In en, this message translates to:
  /// **'What Do You Want to Train'**
  String get kitWorkWhatTrain;

  /// No description provided for @kitWorkDaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get kitWorkDaySun;

  /// No description provided for @kitWorkDayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get kitWorkDayMon;

  /// No description provided for @kitWorkDayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get kitWorkDayTue;

  /// No description provided for @kitWorkDayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get kitWorkDayWed;

  /// No description provided for @kitWorkDayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get kitWorkDayThu;

  /// No description provided for @kitWorkDayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get kitWorkDayFri;

  /// No description provided for @kitWorkDaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get kitWorkDaySat;

  /// No description provided for @kitWorkScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Schedule'**
  String get kitWorkScheduleTitle;

  /// No description provided for @kitWorkMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark Done'**
  String get kitWorkMarkDone;

  /// No description provided for @kitActTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Tracker'**
  String get kitActTitle;

  /// No description provided for @kitActTodayTarget.
  ///
  /// In en, this message translates to:
  /// **'Today Target'**
  String get kitActTodayTarget;

  /// No description provided for @kitActWater.
  ///
  /// In en, this message translates to:
  /// **'Water Intake'**
  String get kitActWater;

  /// No description provided for @kitActSteps.
  ///
  /// In en, this message translates to:
  /// **'Foot Steps'**
  String get kitActSteps;

  /// No description provided for @kitActProgress.
  ///
  /// In en, this message translates to:
  /// **'Activity Progress'**
  String get kitActProgress;

  /// No description provided for @kitActWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get kitActWeekly;

  /// No description provided for @kitActMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get kitActMonthly;

  /// No description provided for @kitActLatestWorkout.
  ///
  /// In en, this message translates to:
  /// **'Latest Workout'**
  String get kitActLatestWorkout;

  /// No description provided for @kitActSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See More'**
  String get kitActSeeMore;

  /// No description provided for @kitActDrinkWater.
  ///
  /// In en, this message translates to:
  /// **'Drinking 300ml Water'**
  String get kitActDrinkWater;

  /// No description provided for @kitActSnack.
  ///
  /// In en, this message translates to:
  /// **'Eat Snack (Fitbar)'**
  String get kitActSnack;

  /// No description provided for @kitActMinAgo.
  ///
  /// In en, this message translates to:
  /// **'About 1 minutes ago'**
  String get kitActMinAgo;

  /// No description provided for @kitActHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'About 3 hours ago'**
  String get kitActHoursAgo;

  /// No description provided for @kitActDaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get kitActDaySun;

  /// No description provided for @kitActDayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get kitActDayMon;

  /// No description provided for @kitActDayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get kitActDayTue;

  /// No description provided for @kitActDayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get kitActDayWed;

  /// No description provided for @kitActDayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get kitActDayThu;

  /// No description provided for @kitActDayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get kitActDayFri;

  /// No description provided for @kitActDaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get kitActDaySat;

  /// No description provided for @kitActLongMon.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get kitActLongMon;

  /// No description provided for @kitActLongTue.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get kitActLongTue;

  /// No description provided for @kitActLongWed.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get kitActLongWed;

  /// No description provided for @kitActLongThu.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get kitActLongThu;

  /// No description provided for @kitActLongFri.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get kitActLongFri;

  /// No description provided for @kitActLongSat.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get kitActLongSat;

  /// No description provided for @kitActLongSun.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get kitActLongSun;

  /// No description provided for @kitNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get kitNotifTitle;

  /// No description provided for @kitNotif1.
  ///
  /// In en, this message translates to:
  /// **'Hey, it’s time for lunch'**
  String get kitNotif1;

  /// No description provided for @kitNotif1Time.
  ///
  /// In en, this message translates to:
  /// **'About 1 minutes ago'**
  String get kitNotif1Time;

  /// No description provided for @kitNotif2.
  ///
  /// In en, this message translates to:
  /// **'Don’t miss your lowerbody workout'**
  String get kitNotif2;

  /// No description provided for @kitNotif3.
  ///
  /// In en, this message translates to:
  /// **'Hey, let’s add some meals for your b'**
  String get kitNotif3;

  /// No description provided for @kitNotifHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'About 3 hours ago'**
  String get kitNotifHoursAgo;

  /// No description provided for @kitNotif4.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, You have finished A..'**
  String get kitNotif4;

  /// No description provided for @kitNotif4Time.
  ///
  /// In en, this message translates to:
  /// **'29 May'**
  String get kitNotif4Time;

  /// No description provided for @kitNotif6.
  ///
  /// In en, this message translates to:
  /// **'Ups, You have missed your Lowerbo...'**
  String get kitNotif6;

  /// No description provided for @kitNotifApr8.
  ///
  /// In en, this message translates to:
  /// **'8 April'**
  String get kitNotifApr8;

  /// No description provided for @kitFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, You Have Finished Your Workout'**
  String get kitFinishedTitle;

  /// No description provided for @kitFinishedQuote.
  ///
  /// In en, this message translates to:
  /// **'Exercises is king and nutrition is queen. Combine the two and you will have a kingdom'**
  String get kitFinishedQuote;

  /// No description provided for @kitFinishedBack.
  ///
  /// In en, this message translates to:
  /// **'Back To Home'**
  String get kitFinishedBack;

  /// No description provided for @kitTabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get kitTabHome;

  /// No description provided for @kitTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get kitTabActivity;

  /// No description provided for @kitTabPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get kitTabPhoto;

  /// No description provided for @kitTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get kitTabProfile;

  /// No description provided for @kitTabWorkoutTracker.
  ///
  /// In en, this message translates to:
  /// **'Workout Tracker'**
  String get kitTabWorkoutTracker;

  /// No description provided for @kitTabMealPlanner.
  ///
  /// In en, this message translates to:
  /// **'Meal Planner'**
  String get kitTabMealPlanner;

  /// No description provided for @kitTabSleepTracker.
  ///
  /// In en, this message translates to:
  /// **'Sleep Tracker'**
  String get kitTabSleepTracker;

  /// No description provided for @kitOnbTitle1.
  ///
  /// In en, this message translates to:
  /// **'Track Your Goal'**
  String get kitOnbTitle1;

  /// No description provided for @kitOnbSub1.
  ///
  /// In en, this message translates to:
  /// **'Don\'t worry if you have trouble determining your goals, We can help you determine your goals and track your goals'**
  String get kitOnbSub1;

  /// No description provided for @kitOnbTitle2.
  ///
  /// In en, this message translates to:
  /// **'Get Burn'**
  String get kitOnbTitle2;

  /// No description provided for @kitOnbSub2.
  ///
  /// In en, this message translates to:
  /// **'Let’s keep burning, to achive yours goals, it hurts only temporarily, if you give up now you will be in pain forever'**
  String get kitOnbSub2;

  /// No description provided for @kitOnbTitle3.
  ///
  /// In en, this message translates to:
  /// **'Eat Well'**
  String get kitOnbTitle3;

  /// No description provided for @kitOnbSub3.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start a healthy lifestyle with us, we can determine your diet every day. healthy eating is fun'**
  String get kitOnbSub3;

  /// No description provided for @kitOnbTitle4.
  ///
  /// In en, this message translates to:
  /// **'Improve Sleep\nQuality'**
  String get kitOnbTitle4;

  /// No description provided for @kitOnbSub4.
  ///
  /// In en, this message translates to:
  /// **'Improve the quality of your sleep with us, good quality sleep can bring a good mood in the morning'**
  String get kitOnbSub4;

  /// No description provided for @kitOnbFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get kitOnbFitness;

  /// No description provided for @kitOnbTagline.
  ///
  /// In en, this message translates to:
  /// **'Everybody Can Train'**
  String get kitOnbTagline;

  /// No description provided for @kitOnbGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get kitOnbGetStarted;

  /// No description provided for @kitCommonSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get kitCommonSelect;

  /// No description provided for @kitCommonView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get kitCommonView;

  /// No description provided for @kitCommonViewMore.
  ///
  /// In en, this message translates to:
  /// **'View More'**
  String get kitCommonViewMore;

  /// No description provided for @kitCommonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get kitCommonToday;

  /// No description provided for @kitCommonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get kitCommonTomorrow;

  /// No description provided for @kitCommonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get kitCommonYesterday;

  /// No description provided for @kitAuthHey.
  ///
  /// In en, this message translates to:
  /// **'Hey there,'**
  String get kitAuthHey;

  /// No description provided for @kitAuthWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get kitAuthWelcomeBack;

  /// No description provided for @kitAuthEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get kitAuthEmail;

  /// No description provided for @kitAuthPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get kitAuthPassword;

  /// No description provided for @kitAuthForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get kitAuthForgot;

  /// No description provided for @kitAuthLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get kitAuthLogin;

  /// No description provided for @kitAuthOr.
  ///
  /// In en, this message translates to:
  /// **'  Or  '**
  String get kitAuthOr;

  /// No description provided for @kitAuthNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account yet? '**
  String get kitAuthNoAccount;

  /// No description provided for @kitAuthRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get kitAuthRegister;

  /// No description provided for @kitAuthCreate.
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get kitAuthCreate;

  /// No description provided for @kitAuthFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get kitAuthFirstName;

  /// No description provided for @kitAuthLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get kitAuthLastName;

  /// No description provided for @kitAuthTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing you accept our Privacy Policy and\nTerm of Use'**
  String get kitAuthTerms;

  /// No description provided for @kitAuthHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get kitAuthHaveAccount;

  /// No description provided for @kitAuthCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s complete your profile'**
  String get kitAuthCompleteTitle;

  /// No description provided for @kitAuthCompleteSub.
  ///
  /// In en, this message translates to:
  /// **'It will help us to know more about you!'**
  String get kitAuthCompleteSub;

  /// No description provided for @kitAuthMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get kitAuthMale;

  /// No description provided for @kitAuthFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get kitAuthFemale;

  /// No description provided for @kitAuthChooseGender.
  ///
  /// In en, this message translates to:
  /// **'Choose Gender'**
  String get kitAuthChooseGender;

  /// No description provided for @kitAuthDob.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get kitAuthDob;

  /// No description provided for @kitAuthWeight.
  ///
  /// In en, this message translates to:
  /// **'Your Weight'**
  String get kitAuthWeight;

  /// No description provided for @kitAuthHeight.
  ///
  /// In en, this message translates to:
  /// **'Your Height'**
  String get kitAuthHeight;

  /// No description provided for @kitAuthKg.
  ///
  /// In en, this message translates to:
  /// **'KG'**
  String get kitAuthKg;

  /// No description provided for @kitAuthCm.
  ///
  /// In en, this message translates to:
  /// **'CM'**
  String get kitAuthCm;

  /// No description provided for @kitAuthNext.
  ///
  /// In en, this message translates to:
  /// **'Next >'**
  String get kitAuthNext;

  /// No description provided for @kitAuthWelcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Stefani'**
  String get kitAuthWelcomeName;

  /// No description provided for @kitAuthAllSet.
  ///
  /// In en, this message translates to:
  /// **'You are all set now, let’s reach your\ngoals together with us'**
  String get kitAuthAllSet;

  /// No description provided for @kitAuthGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go To Home'**
  String get kitAuthGoHome;

  /// No description provided for @kitAuthGoal1.
  ///
  /// In en, this message translates to:
  /// **'Improve Shape'**
  String get kitAuthGoal1;

  /// No description provided for @kitAuthGoal1Sub.
  ///
  /// In en, this message translates to:
  /// **'I have a low amount of body fat\nand need / want to build more\nmuscle'**
  String get kitAuthGoal1Sub;

  /// No description provided for @kitAuthGoal2.
  ///
  /// In en, this message translates to:
  /// **'Lean & Tone'**
  String get kitAuthGoal2;

  /// No description provided for @kitAuthGoal2Sub.
  ///
  /// In en, this message translates to:
  /// **'I’m “skinny fat”. look thin but have\nno shape. I want to add learn\nmuscle in the right way'**
  String get kitAuthGoal2Sub;

  /// No description provided for @kitAuthGoal3.
  ///
  /// In en, this message translates to:
  /// **'Lose a Fat'**
  String get kitAuthGoal3;

  /// No description provided for @kitAuthGoal3Sub.
  ///
  /// In en, this message translates to:
  /// **'I have over 20 lbs to lose. I want to\ndrop all this fat and gain muscle\nmass'**
  String get kitAuthGoal3Sub;

  /// No description provided for @kitAuthGoalQ.
  ///
  /// In en, this message translates to:
  /// **'What is your goal ?'**
  String get kitAuthGoalQ;

  /// No description provided for @kitAuthGoalHelp.
  ///
  /// In en, this message translates to:
  /// **'It will help us to choose a best\nprogram for you'**
  String get kitAuthGoalHelp;

  /// No description provided for @kitAuthConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get kitAuthConfirm;

  /// No description provided for @kitCommonStep.
  ///
  /// In en, this message translates to:
  /// **'Step {no}'**
  String kitCommonStep(String no);

  /// No description provided for @kitMealPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Planner'**
  String get kitMealPlannerTitle;

  /// No description provided for @kitMealNutritions.
  ///
  /// In en, this message translates to:
  /// **'Meal Nutritions'**
  String get kitMealNutritions;

  /// No description provided for @kitMealWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get kitMealWeekly;

  /// No description provided for @kitMealMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get kitMealMonthly;

  /// No description provided for @kitMealMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} mins ago'**
  String kitMealMinsAgo(int n);

  /// No description provided for @kitMealDailySchedule.
  ///
  /// In en, this message translates to:
  /// **'Daily Meal Schedule'**
  String get kitMealDailySchedule;

  /// No description provided for @kitMealCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get kitMealCheck;

  /// No description provided for @kitMealTodayMeals.
  ///
  /// In en, this message translates to:
  /// **'Today Meals'**
  String get kitMealTodayMeals;

  /// No description provided for @kitMealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get kitMealBreakfast;

  /// No description provided for @kitMealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get kitMealLunch;

  /// No description provided for @kitMealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get kitMealDinner;

  /// No description provided for @kitMealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get kitMealSnack;

  /// No description provided for @kitMealSnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get kitMealSnacks;

  /// No description provided for @kitMealDessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get kitMealDessert;

  /// No description provided for @kitMealFoodsCount.
  ///
  /// In en, this message translates to:
  /// **'{n}+ Foods'**
  String kitMealFoodsCount(int n);

  /// No description provided for @kitMealFindSomething.
  ///
  /// In en, this message translates to:
  /// **'Find Something to Eat'**
  String get kitMealFindSomething;

  /// No description provided for @kitMealSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get kitMealSun;

  /// No description provided for @kitSleepSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get kitSleepSun;

  /// No description provided for @kitMealMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get kitMealMon;

  /// No description provided for @kitSleepMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get kitSleepMon;

  /// No description provided for @kitMealTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get kitMealTue;

  /// No description provided for @kitSleepTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get kitSleepTue;

  /// No description provided for @kitMealWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get kitMealWed;

  /// No description provided for @kitSleepWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get kitSleepWed;

  /// No description provided for @kitMealThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get kitMealThu;

  /// No description provided for @kitSleepThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get kitSleepThu;

  /// No description provided for @kitMealFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get kitMealFri;

  /// No description provided for @kitSleepFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get kitSleepFri;

  /// No description provided for @kitMealSat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get kitMealSat;

  /// No description provided for @kitSleepSat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get kitSleepSat;

  /// No description provided for @kitMealSearchPancake.
  ///
  /// In en, this message translates to:
  /// **'Search Pancake'**
  String get kitMealSearchPancake;

  /// No description provided for @kitMealCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get kitMealCategory;

  /// No description provided for @kitMealRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommendation\nfor Diet'**
  String get kitMealRecommendation;

  /// No description provided for @kitMealPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get kitMealPopular;

  /// No description provided for @kitMealScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Schedule'**
  String get kitMealScheduleTitle;

  /// No description provided for @kitMealItemsCalories.
  ///
  /// In en, this message translates to:
  /// **'{n} Items | {cal} calories'**
  String kitMealItemsCalories(int n, int cal);

  /// No description provided for @kitMealTodayNutritions.
  ///
  /// In en, this message translates to:
  /// **'Today Meal Nutritions'**
  String get kitMealTodayNutritions;

  /// No description provided for @kitMealCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get kitMealCalories;

  /// No description provided for @kitMealProteins.
  ///
  /// In en, this message translates to:
  /// **'Proteins'**
  String get kitMealProteins;

  /// No description provided for @kitMealFats.
  ///
  /// In en, this message translates to:
  /// **'Fats'**
  String get kitMealFats;

  /// No description provided for @kitMealCarbo.
  ///
  /// In en, this message translates to:
  /// **'Carbo'**
  String get kitMealCarbo;

  /// No description provided for @kitFoodSalmonNigiri.
  ///
  /// In en, this message translates to:
  /// **'Salmon Nigiri'**
  String get kitFoodSalmonNigiri;

  /// No description provided for @kitFoodLowfatMilk.
  ///
  /// In en, this message translates to:
  /// **'Lowfat Milk'**
  String get kitFoodLowfatMilk;

  /// No description provided for @kitFoodSalad.
  ///
  /// In en, this message translates to:
  /// **'Salad'**
  String get kitFoodSalad;

  /// No description provided for @kitFoodCake.
  ///
  /// In en, this message translates to:
  /// **'Cake'**
  String get kitFoodCake;

  /// No description provided for @kitFoodPie.
  ///
  /// In en, this message translates to:
  /// **'Pie'**
  String get kitFoodPie;

  /// No description provided for @kitFoodSmoothies.
  ///
  /// In en, this message translates to:
  /// **'Smoothies'**
  String get kitFoodSmoothies;

  /// No description provided for @kitFoodBlueberryPancake.
  ///
  /// In en, this message translates to:
  /// **'Blueberry Pancake'**
  String get kitFoodBlueberryPancake;

  /// No description provided for @kitFoodHoneyPancake.
  ///
  /// In en, this message translates to:
  /// **'Honey Pancake'**
  String get kitFoodHoneyPancake;

  /// No description provided for @kitFoodCanaiBread.
  ///
  /// In en, this message translates to:
  /// **'Canai Bread'**
  String get kitFoodCanaiBread;

  /// No description provided for @kitFoodMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get kitFoodMedium;

  /// No description provided for @kitFoodEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get kitFoodEasy;

  /// No description provided for @kitFoodCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get kitFoodCoffee;

  /// No description provided for @kitFoodChickenSteak.
  ///
  /// In en, this message translates to:
  /// **'Chicken Steak'**
  String get kitFoodChickenSteak;

  /// No description provided for @kitFoodMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get kitFoodMilk;

  /// No description provided for @kitFoodOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get kitFoodOrange;

  /// No description provided for @kitFoodApplePie.
  ///
  /// In en, this message translates to:
  /// **'Apple Pie'**
  String get kitFoodApplePie;

  /// No description provided for @kitFoodOatmeal.
  ///
  /// In en, this message translates to:
  /// **'Oatmeal'**
  String get kitFoodOatmeal;

  /// No description provided for @kitFoodWheatFlour.
  ///
  /// In en, this message translates to:
  /// **'Wheat Flour'**
  String get kitFoodWheatFlour;

  /// No description provided for @kitFoodSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get kitFoodSugar;

  /// No description provided for @kitFoodBakingSoda.
  ///
  /// In en, this message translates to:
  /// **'Baking Soda'**
  String get kitFoodBakingSoda;

  /// No description provided for @kitFoodEggs.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get kitFoodEggs;

  /// No description provided for @kitFoodNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get kitFoodNutrition;

  /// No description provided for @kitFoodDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Descriptions'**
  String get kitFoodDescriptions;

  /// No description provided for @kitFoodReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read More ...'**
  String get kitFoodReadMore;

  /// No description provided for @kitFoodReadLess.
  ///
  /// In en, this message translates to:
  /// **'Read Less'**
  String get kitFoodReadLess;

  /// No description provided for @kitFoodIngredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients That You\nWill Need'**
  String get kitFoodIngredientsTitle;

  /// No description provided for @kitFoodStepByStep.
  ///
  /// In en, this message translates to:
  /// **'Step by Step'**
  String get kitFoodStepByStep;

  /// No description provided for @kitFoodStep1.
  ///
  /// In en, this message translates to:
  /// **'Prepare all of the ingredients that needed'**
  String get kitFoodStep1;

  /// No description provided for @kitFoodStep2.
  ///
  /// In en, this message translates to:
  /// **'Mix flour, sugar, salt, and baking powder'**
  String get kitFoodStep2;

  /// No description provided for @kitFoodStep3.
  ///
  /// In en, this message translates to:
  /// **'In a separate bowl, mix the eggs and liquid milk until blended'**
  String get kitFoodStep3;

  /// No description provided for @kitFoodStep4.
  ///
  /// In en, this message translates to:
  /// **'Pour the egg and milk mixture into the dry ingredients and stir until smooth'**
  String get kitFoodStep4;

  /// No description provided for @kitFoodDescription.
  ///
  /// In en, this message translates to:
  /// **'Pancakes are a favorite breakfast for many people, and who can resist them? Especially with a splash of real honey on top, everyone loves that! Besides being delicious, they are quick to make and easy to customize with your favorite toppings.'**
  String get kitFoodDescription;

  /// No description provided for @kitFoodMins.
  ///
  /// In en, this message translates to:
  /// **'{n}mins'**
  String kitFoodMins(int n);

  /// No description provided for @kitFoodFats.
  ///
  /// In en, this message translates to:
  /// **'{n}g fats'**
  String kitFoodFats(int n);

  /// No description provided for @kitFoodProteins.
  ///
  /// In en, this message translates to:
  /// **'{n}g proteins'**
  String kitFoodProteins(int n);

  /// No description provided for @kitFoodCarbo.
  ///
  /// In en, this message translates to:
  /// **'{n}g carbo'**
  String kitFoodCarbo(int n);

  /// No description provided for @kitFoodGrams.
  ///
  /// In en, this message translates to:
  /// **'{n}grm'**
  String kitFoodGrams(int n);

  /// No description provided for @kitFoodTbsp.
  ///
  /// In en, this message translates to:
  /// **'{n} tbsp'**
  String kitFoodTbsp(int n);

  /// No description provided for @kitFoodTsp.
  ///
  /// In en, this message translates to:
  /// **'{n}tsp'**
  String kitFoodTsp(int n);

  /// No description provided for @kitFoodEggCount.
  ///
  /// In en, this message translates to:
  /// **'{n} items'**
  String kitFoodEggCount(int n);

  /// No description provided for @kitFoodItemsHeader.
  ///
  /// In en, this message translates to:
  /// **'{n} Items'**
  String kitFoodItemsHeader(int n);

  /// No description provided for @kitFoodStepsHeader.
  ///
  /// In en, this message translates to:
  /// **'{n} Steps'**
  String kitFoodStepsHeader(int n);

  /// No description provided for @kitFoodBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String kitFoodBy(String name);

  /// No description provided for @kitFoodAddToMeal.
  ///
  /// In en, this message translates to:
  /// **'Add to {meal} Meal'**
  String kitFoodAddToMeal(String meal);

  /// No description provided for @kitSleepTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Tracker'**
  String get kitSleepTrackerTitle;

  /// No description provided for @kitSleepHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour} other{{n} hours}}'**
  String kitSleepHours(int n);

  /// No description provided for @kitSleepLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last Night Sleep'**
  String get kitSleepLastNight;

  /// No description provided for @kitSleepLastNightValue.
  ///
  /// In en, this message translates to:
  /// **'8h 20m'**
  String get kitSleepLastNightValue;

  /// No description provided for @kitSleepDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Sleep Schedule'**
  String get kitSleepDaily;

  /// No description provided for @kitSleepCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get kitSleepCheck;

  /// No description provided for @kitSleepTodaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today Schedule'**
  String get kitSleepTodaySchedule;

  /// No description provided for @kitSleepBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get kitSleepBedtime;

  /// No description provided for @kitSleepAlarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get kitSleepAlarm;

  /// No description provided for @kitSleepInDuration.
  ///
  /// In en, this message translates to:
  /// **'in {h}hours {m}minutes'**
  String kitSleepInDuration(int h, int m);

  /// No description provided for @kitSleepHm.
  ///
  /// In en, this message translates to:
  /// **'{h}hours {m}minutes'**
  String kitSleepHm(int h, int m);

  /// No description provided for @kitSleepScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Schedule'**
  String get kitSleepScheduleTitle;

  /// No description provided for @kitSleepIdeal.
  ///
  /// In en, this message translates to:
  /// **'Ideal Hours for Sleep'**
  String get kitSleepIdeal;

  /// No description provided for @kitSleepLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get kitSleepLearnMore;

  /// No description provided for @kitSleepYourSchedule.
  ///
  /// In en, this message translates to:
  /// **'Your Schedule'**
  String get kitSleepYourSchedule;

  /// No description provided for @kitSleepTonight.
  ///
  /// In en, this message translates to:
  /// **'You will get {h}hours {m}minutes\nfor tonight'**
  String kitSleepTonight(int h, int m);

  /// No description provided for @kitSleepAddAlarm.
  ///
  /// In en, this message translates to:
  /// **'Add Alarm'**
  String get kitSleepAddAlarm;

  /// No description provided for @kitSleepHoursOfSleep.
  ///
  /// In en, this message translates to:
  /// **'Hours of sleep'**
  String get kitSleepHoursOfSleep;

  /// No description provided for @kitSleepRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get kitSleepRepeat;

  /// No description provided for @kitSleepMonToFri.
  ///
  /// In en, this message translates to:
  /// **'Mon to Fri'**
  String get kitSleepMonToFri;

  /// No description provided for @kitSleepVibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibrate When Alarm Sound'**
  String get kitSleepVibrate;

  /// No description provided for @kitSleepAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get kitSleepAdd;

  /// No description provided for @kitPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress Photo'**
  String get kitPhotoTitle;

  /// No description provided for @kitPhotoReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder!'**
  String get kitPhotoReminder;

  /// No description provided for @kitPhotoNext.
  ///
  /// In en, this message translates to:
  /// **'Next Photos Fall On July 08'**
  String get kitPhotoNext;

  /// No description provided for @kitPhotoTrack.
  ///
  /// In en, this message translates to:
  /// **'Track Your Progress Each\nMonth With Photo'**
  String get kitPhotoTrack;

  /// No description provided for @kitPhotoLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get kitPhotoLearnMore;

  /// No description provided for @kitPhotoCompareMy.
  ///
  /// In en, this message translates to:
  /// **'Compare my Photo'**
  String get kitPhotoCompareMy;

  /// No description provided for @kitPhotoCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get kitPhotoCompare;

  /// No description provided for @kitPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get kitPhotoGallery;

  /// No description provided for @kitPhotoSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get kitPhotoSeeMore;

  /// No description provided for @kitPhotoDate1.
  ///
  /// In en, this message translates to:
  /// **'2 June'**
  String get kitPhotoDate1;

  /// No description provided for @kitPhotoDate2.
  ///
  /// In en, this message translates to:
  /// **'5 May'**
  String get kitPhotoDate2;

  /// No description provided for @kitPhotoComparison.
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get kitPhotoComparison;

  /// No description provided for @kitPhotoSelectMonth1.
  ///
  /// In en, this message translates to:
  /// **'Select Month 1'**
  String get kitPhotoSelectMonth1;

  /// No description provided for @kitPhotoSelectMonth2.
  ///
  /// In en, this message translates to:
  /// **'Select Month 2'**
  String get kitPhotoSelectMonth2;

  /// No description provided for @kitPhotoSelectMonth.
  ///
  /// In en, this message translates to:
  /// **'Select Month'**
  String get kitPhotoSelectMonth;

  /// No description provided for @kitPhotoResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get kitPhotoResult;

  /// No description provided for @kitPhotoPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get kitPhotoPhoto;

  /// No description provided for @kitPhotoStatistic.
  ///
  /// In en, this message translates to:
  /// **'Statistic'**
  String get kitPhotoStatistic;

  /// No description provided for @kitPhotoAvgProgress.
  ///
  /// In en, this message translates to:
  /// **'Average Progress'**
  String get kitPhotoAvgProgress;

  /// No description provided for @kitPhotoGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get kitPhotoGood;

  /// No description provided for @kitPhotoFront.
  ///
  /// In en, this message translates to:
  /// **'Front Facing'**
  String get kitPhotoFront;

  /// No description provided for @kitPhotoBack.
  ///
  /// In en, this message translates to:
  /// **'Back Facing'**
  String get kitPhotoBack;

  /// No description provided for @kitPhotoLeft.
  ///
  /// In en, this message translates to:
  /// **'Left Facing'**
  String get kitPhotoLeft;

  /// No description provided for @kitPhotoRight.
  ///
  /// In en, this message translates to:
  /// **'Right Facing'**
  String get kitPhotoRight;

  /// No description provided for @kitPhotoLoseWeight.
  ///
  /// In en, this message translates to:
  /// **'Lose Weight'**
  String get kitPhotoLoseWeight;

  /// No description provided for @kitPhotoHeight.
  ///
  /// In en, this message translates to:
  /// **'Height Increase'**
  String get kitPhotoHeight;

  /// No description provided for @kitPhotoMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle Mass Increase'**
  String get kitPhotoMuscle;

  /// No description provided for @kitPhotoAbs.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get kitPhotoAbs;

  /// No description provided for @kitPhotoBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get kitPhotoBackHome;

  /// No description provided for @kitPhotoMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} mins ago'**
  String kitPhotoMinsAgo(int n);

  /// No description provided for @kitPhotoMonth1.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get kitPhotoMonth1;

  /// No description provided for @kitPhotoMs1.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get kitPhotoMs1;

  /// No description provided for @kitPhotoMonth2.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get kitPhotoMonth2;

  /// No description provided for @kitPhotoMs2.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get kitPhotoMs2;

  /// No description provided for @kitPhotoMonth3.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get kitPhotoMonth3;

  /// No description provided for @kitPhotoMs3.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get kitPhotoMs3;

  /// No description provided for @kitPhotoMonth4.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get kitPhotoMonth4;

  /// No description provided for @kitPhotoMs4.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get kitPhotoMs4;

  /// No description provided for @kitPhotoMonth5.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get kitPhotoMonth5;

  /// No description provided for @kitPhotoMs5.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get kitPhotoMs5;

  /// No description provided for @kitPhotoMonth6.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get kitPhotoMonth6;

  /// No description provided for @kitPhotoMs6.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get kitPhotoMs6;

  /// No description provided for @kitPhotoMonth7.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get kitPhotoMonth7;

  /// No description provided for @kitPhotoMs7.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get kitPhotoMs7;

  /// No description provided for @kitPhotoMonth8.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get kitPhotoMonth8;

  /// No description provided for @kitPhotoMonth9.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get kitPhotoMonth9;

  /// No description provided for @kitPhotoMonth10.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get kitPhotoMonth10;

  /// No description provided for @kitPhotoMonth11.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get kitPhotoMonth11;

  /// No description provided for @kitPhotoMonth12.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get kitPhotoMonth12;

  /// No description provided for @kitHomeWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back,'**
  String get kitHomeWelcomeBack;

  /// No description provided for @kitHomeBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI (Body Mass Index)'**
  String get kitHomeBmi;

  /// No description provided for @kitHomeNormalWeight.
  ///
  /// In en, this message translates to:
  /// **'You have a normal weight'**
  String get kitHomeNormalWeight;

  /// No description provided for @kitHomeTodayTarget.
  ///
  /// In en, this message translates to:
  /// **'Today Target'**
  String get kitHomeTodayTarget;

  /// No description provided for @kitHomeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get kitHomeCheck;

  /// No description provided for @kitHomeActivityStatus.
  ///
  /// In en, this message translates to:
  /// **'Activity Status'**
  String get kitHomeActivityStatus;

  /// No description provided for @kitHomeHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get kitHomeHeartRate;

  /// No description provided for @kitHomeWaterIntake.
  ///
  /// In en, this message translates to:
  /// **'Water Intake'**
  String get kitHomeWaterIntake;

  /// No description provided for @kitHomeWaterTotal.
  ///
  /// In en, this message translates to:
  /// **'4 Liters'**
  String get kitHomeWaterTotal;

  /// No description provided for @kitHomeRealtime.
  ///
  /// In en, this message translates to:
  /// **'Real time updates'**
  String get kitHomeRealtime;

  /// No description provided for @kitHomeWaterNow.
  ///
  /// In en, this message translates to:
  /// **'4pm - now'**
  String get kitHomeWaterNow;

  /// No description provided for @kitHomeSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get kitHomeSleep;

  /// No description provided for @kitHomeSleepValue.
  ///
  /// In en, this message translates to:
  /// **'8h 20m'**
  String get kitHomeSleepValue;

  /// No description provided for @kitHomeCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get kitHomeCalories;

  /// No description provided for @kitHomeCalLeft.
  ///
  /// In en, this message translates to:
  /// **'230kCal\nleft'**
  String get kitHomeCalLeft;

  /// No description provided for @kitHomeWorkoutProgress.
  ///
  /// In en, this message translates to:
  /// **'Workout Progress'**
  String get kitHomeWorkoutProgress;

  /// No description provided for @kitHomeWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get kitHomeWeekly;

  /// No description provided for @kitHomeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get kitHomeMonthly;

  /// No description provided for @kitHomeLatestWorkout.
  ///
  /// In en, this message translates to:
  /// **'Latest Workout'**
  String get kitHomeLatestWorkout;

  /// No description provided for @kitHomeSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See More'**
  String get kitHomeSeeMore;

  /// No description provided for @kitHomeWorkoutFull.
  ///
  /// In en, this message translates to:
  /// **'Full Body Workout'**
  String get kitHomeWorkoutFull;

  /// No description provided for @kitHomeWorkoutLower.
  ///
  /// In en, this message translates to:
  /// **'Lower Body Workout'**
  String get kitHomeWorkoutLower;

  /// No description provided for @kitHomeWorkoutAb.
  ///
  /// In en, this message translates to:
  /// **'Ab Workout'**
  String get kitHomeWorkoutAb;

  /// No description provided for @kitHomeSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get kitHomeSun;

  /// No description provided for @kitHomeMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get kitHomeMon;

  /// No description provided for @kitHomeTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get kitHomeTue;

  /// No description provided for @kitHomeWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get kitHomeWed;

  /// No description provided for @kitHomeThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get kitHomeThu;

  /// No description provided for @kitHomeFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get kitHomeFri;

  /// No description provided for @kitHomeSat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get kitHomeSat;

  /// No description provided for @kitHomeMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} mins ago'**
  String kitHomeMinsAgo(int n);

  /// No description provided for @kitCommonWorkoutMeta.
  ///
  /// In en, this message translates to:
  /// **'{kcal} Calories Burn | {time}minutes'**
  String kitCommonWorkoutMeta(String kcal, String time);

  /// No description provided for @kitProfilePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal Data'**
  String get kitProfilePersonal;

  /// No description provided for @kitProfileAchievement.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get kitProfileAchievement;

  /// No description provided for @kitProfileActivityHistory.
  ///
  /// In en, this message translates to:
  /// **'Activity History'**
  String get kitProfileActivityHistory;

  /// No description provided for @kitProfileWorkoutProgress.
  ///
  /// In en, this message translates to:
  /// **'Workout Progress'**
  String get kitProfileWorkoutProgress;

  /// No description provided for @kitProfileContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get kitProfileContact;

  /// No description provided for @kitProfilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get kitProfilePrivacy;

  /// No description provided for @kitProfileSetting.
  ///
  /// In en, this message translates to:
  /// **'Setting'**
  String get kitProfileSetting;

  /// No description provided for @kitProfileProgram.
  ///
  /// In en, this message translates to:
  /// **'Lose a Fat Program'**
  String get kitProfileProgram;

  /// No description provided for @kitProfileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get kitProfileEdit;

  /// No description provided for @kitProfileHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get kitProfileHeight;

  /// No description provided for @kitProfileWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get kitProfileWeight;

  /// No description provided for @kitProfileAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get kitProfileAge;

  /// No description provided for @kitProfileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get kitProfileAccount;

  /// No description provided for @kitProfileNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get kitProfileNotification;

  /// No description provided for @kitProfilePopup.
  ///
  /// In en, this message translates to:
  /// **'Pop-up Notification'**
  String get kitProfilePopup;

  /// No description provided for @kitProfileOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kitProfileOther;

  /// No description provided for @kitProfileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get kitProfileLanguage;

  /// No description provided for @kitProfileLangSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get kitProfileLangSystem;

  /// No description provided for @kitProfileLangVi.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get kitProfileLangVi;

  /// No description provided for @kitProfileLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get kitProfileLangEn;

  /// No description provided for @schedEmptyDay.
  ///
  /// In en, this message translates to:
  /// **'No workouts scheduled for this day'**
  String get schedEmptyDay;

  /// No description provided for @schedPickExercise.
  ///
  /// In en, this message translates to:
  /// **'Choose an exercise'**
  String get schedPickExercise;

  /// No description provided for @schedSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get schedSearchHint;

  /// No description provided for @schedNoResults.
  ///
  /// In en, this message translates to:
  /// **'No exercises found'**
  String get schedNoResults;

  /// No description provided for @schedNotChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get schedNotChosen;

  /// No description provided for @schedDiffEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get schedDiffEasy;

  /// No description provided for @schedDiffMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get schedDiffMedium;

  /// No description provided for @schedDiffHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get schedDiffHard;

  /// No description provided for @schedSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get schedSets;

  /// No description provided for @schedReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get schedReps;

  /// No description provided for @schedSetsReps.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets x {reps} reps'**
  String schedSetsReps(int sets, int reps);

  /// No description provided for @schedPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose an exercise first'**
  String get schedPickFirst;

  /// No description provided for @schedSaved.
  ///
  /// In en, this message translates to:
  /// **'Schedule saved'**
  String get schedSaved;

  /// No description provided for @schedMarkUndone.
  ///
  /// In en, this message translates to:
  /// **'Mark Not Done'**
  String get schedMarkUndone;

  /// No description provided for @schedDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this workout?'**
  String get schedDeleteTitle;

  /// No description provided for @schedDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get schedDelete;

  /// No description provided for @schedCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get schedCancel;

  /// No description provided for @schedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load exercises'**
  String get schedLoadFailed;

  /// No description provided for @actAgoNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get actAgoNow;

  /// No description provided for @actAgoMin.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute ago} other{{n} minutes ago}}'**
  String actAgoMin(int n);

  /// No description provided for @actAgoHour.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour ago} other{{n} hours ago}}'**
  String actAgoHour(int n);

  /// No description provided for @actAgoDay.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day ago} other{{n} days ago}}'**
  String actAgoDay(int n);

  /// No description provided for @actSetsReps.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets x {reps} reps'**
  String actSetsReps(int sets, int reps);

  /// No description provided for @actNoWorkout.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet'**
  String get actNoWorkout;

  /// No description provided for @actNoNotif.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get actNoNotif;

  /// No description provided for @actExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get actExercise;

  /// No description provided for @actSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get actSets;

  /// No description provided for @actReps.
  ///
  /// In en, this message translates to:
  /// **'Reps per set'**
  String get actReps;

  /// No description provided for @actDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get actDuration;

  /// No description provided for @actDurationValue.
  ///
  /// In en, this message translates to:
  /// **'{m} min {s} s'**
  String actDurationValue(int m, int s);

  /// No description provided for @actCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed at'**
  String get actCompletedAt;

  /// No description provided for @actCaloriesEst.
  ///
  /// In en, this message translates to:
  /// **'Calories (estimate)'**
  String get actCaloriesEst;

  /// No description provided for @actTotalReps.
  ///
  /// In en, this message translates to:
  /// **'{n} reps'**
  String actTotalReps(int n);

  /// No description provided for @progLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load exercises'**
  String get progLoadError;

  /// No description provided for @progRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get progRetry;

  /// No description provided for @progEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exercises available'**
  String get progEmpty;

  /// No description provided for @progSaved.
  ///
  /// In en, this message translates to:
  /// **'Workout saved'**
  String get progSaved;

  /// No description provided for @progSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save workout. Check your connection.'**
  String get progSaveFailed;

  /// No description provided for @progCheckCamera.
  ///
  /// In en, this message translates to:
  /// **'Check form with camera'**
  String get progCheckCamera;

  /// No description provided for @progSetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get progSetsLabel;

  /// No description provided for @progRepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get progRepsLabel;

  /// No description provided for @progKcalEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {n} kcal (estimate)'**
  String progKcalEstimate(int n);

  /// No description provided for @progNoVideo.
  ///
  /// In en, this message translates to:
  /// **'No demo video yet'**
  String get progNoVideo;

  /// No description provided for @progNoSteps.
  ///
  /// In en, this message translates to:
  /// **'No step-by-step guide for this exercise'**
  String get progNoSteps;

  /// No description provided for @progMuscleEquip.
  ///
  /// In en, this message translates to:
  /// **'{target} | {equipment}'**
  String progMuscleEquip(String target, String equipment);

  /// No description provided for @progDetailInfo.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises | {mins} mins'**
  String progDetailInfo(int count, int mins);

  /// No description provided for @profName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profName;

  /// No description provided for @profGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profGender;

  /// No description provided for @profMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get profMale;

  /// No description provided for @profFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get profFemale;

  /// No description provided for @profOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profOther;

  /// No description provided for @profBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get profBirthYear;

  /// No description provided for @profGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get profGoal;

  /// No description provided for @profGoalLose.
  ///
  /// In en, this message translates to:
  /// **'Lose fat'**
  String get profGoalLose;

  /// No description provided for @profGoalMuscle.
  ///
  /// In en, this message translates to:
  /// **'Build muscle'**
  String get profGoalMuscle;

  /// No description provided for @profGoalFit.
  ///
  /// In en, this message translates to:
  /// **'Stay fit'**
  String get profGoalFit;

  /// No description provided for @profErrHeight.
  ///
  /// In en, this message translates to:
  /// **'Height must be 50-250 cm'**
  String get profErrHeight;

  /// No description provided for @profErrWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight must be 20-400 kg'**
  String get profErrWeight;

  /// No description provided for @profErrYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year is not valid'**
  String get profErrYear;

  /// No description provided for @profSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profSaved;

  /// No description provided for @profLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load data. Is the backend running?'**
  String get profLoadFailed;

  /// No description provided for @profRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get profRetry;

  /// No description provided for @profNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet'**
  String get profNoHistory;

  /// No description provided for @profCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get profCopy;

  /// No description provided for @profCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get profCopied;

  /// No description provided for @profCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profCancel;

  /// No description provided for @profConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get profConfirm;

  /// No description provided for @profContactIntro.
  ///
  /// In en, this message translates to:
  /// **'Questions or feedback? Reach out:'**
  String get profContactIntro;

  /// No description provided for @profNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profNotSet;

  /// No description provided for @profNoName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profNoName;

  /// No description provided for @profBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI {value}'**
  String profBmi(String value);

  /// No description provided for @achFirst.
  ///
  /// In en, this message translates to:
  /// **'First workout'**
  String get achFirst;

  /// No description provided for @achFirstDesc.
  ///
  /// In en, this message translates to:
  /// **'Log your first workout'**
  String get achFirstDesc;

  /// No description provided for @achTen.
  ///
  /// In en, this message translates to:
  /// **'10 workouts'**
  String get achTen;

  /// No description provided for @achTenDesc.
  ///
  /// In en, this message translates to:
  /// **'Log 10 workouts'**
  String get achTenDesc;

  /// No description provided for @achReps100.
  ///
  /// In en, this message translates to:
  /// **'100 reps'**
  String get achReps100;

  /// No description provided for @achReps100Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach 100 total reps'**
  String get achReps100Desc;

  /// No description provided for @achReps1000.
  ///
  /// In en, this message translates to:
  /// **'1000 reps'**
  String get achReps1000;

  /// No description provided for @achReps1000Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach 1000 total reps'**
  String get achReps1000Desc;

  /// No description provided for @achStreak3.
  ///
  /// In en, this message translates to:
  /// **'3-day streak'**
  String get achStreak3;

  /// No description provided for @achStreak3Desc.
  ///
  /// In en, this message translates to:
  /// **'Work out 3 days in a row'**
  String get achStreak3Desc;

  /// No description provided for @achStreak7.
  ///
  /// In en, this message translates to:
  /// **'7-day streak'**
  String get achStreak7;

  /// No description provided for @achStreak7Desc.
  ///
  /// In en, this message translates to:
  /// **'Work out 7 days in a row'**
  String get achStreak7Desc;

  /// No description provided for @privDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get privDataTitle;

  /// No description provided for @privDataBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile and schedule are stored on this device. Workout logs and a profile backup are sent to this app\'s own server.'**
  String get privDataBody;

  /// No description provided for @privCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get privCameraTitle;

  /// No description provided for @privCameraBody.
  ///
  /// In en, this message translates to:
  /// **'Pose checking runs on the device. Camera frames are never uploaded or saved.'**
  String get privCameraBody;

  /// No description provided for @privNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get privNotifTitle;

  /// No description provided for @privNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders are sent through Firebase Cloud Messaging. You can turn them off in Profile at any time.'**
  String get privNotifBody;

  /// No description provided for @privDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting data'**
  String get privDeleteTitle;

  /// No description provided for @privDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Use Setting to clear the profile and schedule stored on this device.'**
  String get privDeleteBody;

  /// No description provided for @setClearSchedule.
  ///
  /// In en, this message translates to:
  /// **'Clear workout schedule'**
  String get setClearSchedule;

  /// No description provided for @setClearScheduleDesc.
  ///
  /// In en, this message translates to:
  /// **'Removes all scheduled workouts on this device.'**
  String get setClearScheduleDesc;

  /// No description provided for @setClearProfile.
  ///
  /// In en, this message translates to:
  /// **'Clear profile'**
  String get setClearProfile;

  /// No description provided for @setClearProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'Removes the profile stored on this device.'**
  String get setClearProfileDesc;

  /// No description provided for @setDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get setDone;

  /// No description provided for @setAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get setAbout;

  /// No description provided for @homeBmiUnder.
  ///
  /// In en, this message translates to:
  /// **'You are underweight'**
  String get homeBmiUnder;

  /// No description provided for @homeBmiOver.
  ///
  /// In en, this message translates to:
  /// **'You are overweight'**
  String get homeBmiOver;

  /// No description provided for @homeBmiObese.
  ///
  /// In en, this message translates to:
  /// **'You are obese'**
  String get homeBmiObese;

  /// No description provided for @homeBmiNone.
  ///
  /// In en, this message translates to:
  /// **'Add your height and weight'**
  String get homeBmiNone;

  /// No description provided for @poseSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get poseSwitchCamera;

  /// No description provided for @authGuest.
  ///
  /// In en, this message translates to:
  /// **'Try without an account'**
  String get authGuest;

  /// No description provided for @authNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not set up in this build (missing API URL). You can try as a guest.'**
  String get authNotConfigured;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered'**
  String get authEmailTaken;

  /// No description provided for @authConfirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox to confirm your email, then sign in'**
  String get authConfirmEmail;

  /// No description provided for @authNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get authNetwork;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authFailed;

  /// No description provided for @authFillAll.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields'**
  String get authFillAll;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Email is not valid'**
  String get authInvalidEmail;

  /// No description provided for @authPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get authPasswordShort;

  /// No description provided for @authAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms to continue'**
  String get authAcceptTerms;

  /// No description provided for @authWelcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String authWelcomeName(String name);

  /// No description provided for @setAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get setAccount;

  /// No description provided for @setGuestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest (data stays on this device)'**
  String get setGuestAccount;

  /// No description provided for @setSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get setSignOut;

  /// No description provided for @setSignOutDesc.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to see your data.'**
  String get setSignOutDesc;

  /// No description provided for @setLeaveGuest.
  ///
  /// In en, this message translates to:
  /// **'Leave guest mode'**
  String get setLeaveGuest;

  /// No description provided for @setLeaveGuestDesc.
  ///
  /// In en, this message translates to:
  /// **'Go back to sign up or sign in. Guest data stays on this device for next time; it is not moved to an account.'**
  String get setLeaveGuestDesc;

  /// No description provided for @authWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get authWelcome;

  /// No description provided for @profAvatarGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get profAvatarGallery;

  /// No description provided for @profAvatarCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get profAvatarCamera;

  /// No description provided for @profAvatarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profAvatarRemove;

  /// No description provided for @profAvatarFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get the photo'**
  String get profAvatarFailed;

  /// No description provided for @profAvatarChange.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get profAvatarChange;

  /// No description provided for @kitAuthConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get kitAuthConfirmPassword;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordMismatch;

  /// No description provided for @kitActTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest timer'**
  String get kitActTimerTitle;

  /// No description provided for @kitActTimerHint.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get kitActTimerHint;

  /// No description provided for @kitActTimerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get kitActTimerStart;

  /// No description provided for @kitActTimerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get kitActTimerPause;

  /// No description provided for @kitActTimerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get kitActTimerReset;

  /// No description provided for @kitActTimerDone.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get kitActTimerDone;

  /// No description provided for @kitActWorkoutReminder.
  ///
  /// In en, this message translates to:
  /// **'Time to work out'**
  String get kitActWorkoutReminder;

  /// No description provided for @kitActRemind.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get kitActRemind;

  /// No description provided for @kitActOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get kitActOn;

  /// No description provided for @kitActOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get kitActOff;

  /// No description provided for @kitActOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get kitActOk;

  /// No description provided for @kitActClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get kitActClose;

  /// No description provided for @kitActAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get kitActAll;

  /// No description provided for @kitActEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get kitActEdit;

  /// No description provided for @kitActEditSchedule.
  ///
  /// In en, this message translates to:
  /// **'Edit Schedule'**
  String get kitActEditSchedule;

  /// No description provided for @kitActNotScheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled'**
  String get kitActNotScheduled;

  /// No description provided for @kitActNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming workouts. Add one in the schedule.'**
  String get kitActNoUpcoming;

  /// No description provided for @kitActNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get kitActNoData;

  /// No description provided for @kitActEditAlarm.
  ///
  /// In en, this message translates to:
  /// **'Edit Alarm'**
  String get kitActEditAlarm;

  /// No description provided for @kitActDeleteAlarm.
  ///
  /// In en, this message translates to:
  /// **'Delete this sleep schedule?'**
  String get kitActDeleteAlarm;

  /// No description provided for @kitActNoAlarm.
  ///
  /// In en, this message translates to:
  /// **'No sleep schedule yet. Tap + to add one.'**
  String get kitActNoAlarm;

  /// No description provided for @kitActOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get kitActOnce;

  /// No description provided for @kitActEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get kitActEveryDay;

  /// No description provided for @kitActWakeUp.
  ///
  /// In en, this message translates to:
  /// **'Wake-up time'**
  String get kitActWakeUp;

  /// No description provided for @kitActLogSleep.
  ///
  /// In en, this message translates to:
  /// **'Log last night'**
  String get kitActLogSleep;

  /// No description provided for @kitActNoSleepData.
  ///
  /// In en, this message translates to:
  /// **'No sleep logged in the last 7 days'**
  String get kitActNoSleepData;

  /// No description provided for @kitActBedtimeBody.
  ///
  /// In en, this message translates to:
  /// **'Time to sleep. Alarm at {time}'**
  String kitActBedtimeBody(String time);

  /// No description provided for @kitActWakeBody.
  ///
  /// In en, this message translates to:
  /// **'Good morning, time to wake up'**
  String get kitActWakeBody;

  /// No description provided for @kitActSleepTips.
  ///
  /// In en, this message translates to:
  /// **'Adults need 7-9 hours of sleep. Go to bed at the same time every day, avoid screens and caffeine before bed, and keep your room dark and cool.'**
  String get kitActSleepTips;

  /// No description provided for @kitActNoMeals.
  ///
  /// In en, this message translates to:
  /// **'No meals today. Pick a meal below to add food.'**
  String get kitActNoMeals;

  /// No description provided for @kitActMealReminder.
  ///
  /// In en, this message translates to:
  /// **'Meal time'**
  String get kitActMealReminder;

  /// No description provided for @kitActReminderSet.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {time}'**
  String kitActReminderSet(String time);

  /// No description provided for @kitActReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Reminder turned off'**
  String get kitActReminderOff;

  /// No description provided for @profGuestBanner.
  ///
  /// In en, this message translates to:
  /// **'Guest mode'**
  String get profGuestBanner;

  /// No description provided for @profGuestBannerDesc.
  ///
  /// In en, this message translates to:
  /// **'Data is stored on this device only. Sign up to sync across devices.'**
  String get profGuestBannerDesc;

  /// No description provided for @profWeightProgress.
  ///
  /// In en, this message translates to:
  /// **'Weight progress'**
  String get profWeightProgress;

  /// No description provided for @profWeightLog.
  ///
  /// In en, this message translates to:
  /// **'Log weight'**
  String get profWeightLog;

  /// No description provided for @profWeightEmpty.
  ///
  /// In en, this message translates to:
  /// **'No weight entries yet.'**
  String get profWeightEmpty;

  /// No description provided for @profWeightPrompt.
  ///
  /// In en, this message translates to:
  /// **'Today\'s weight (kg)'**
  String get profWeightPrompt;

  /// No description provided for @profWeeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get profWeeklyGoal;

  /// No description provided for @profWeekProgress.
  ///
  /// In en, this message translates to:
  /// **'This week: {done}/{goal} sessions'**
  String profWeekProgress(int done, int goal);

  /// No description provided for @profDaysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{n} sessions/week'**
  String profDaysPerWeek(int n);

  /// No description provided for @ppEmpty.
  ///
  /// In en, this message translates to:
  /// **'No progress photos yet. Tap the camera button to take your first one.'**
  String get ppEmpty;

  /// No description provided for @ppNextOn.
  ///
  /// In en, this message translates to:
  /// **'Next photo around {date}'**
  String ppNextOn(String date);

  /// No description provided for @ppSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save progress photo'**
  String get ppSaveTitle;

  /// No description provided for @ppAngle.
  ///
  /// In en, this message translates to:
  /// **'Angle'**
  String get ppAngle;

  /// No description provided for @ppWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get ppWeight;

  /// No description provided for @ppHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get ppHeight;

  /// No description provided for @ppBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat (%) - optional'**
  String get ppBodyFat;

  /// No description provided for @ppSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ppSave;

  /// No description provided for @ppCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ppCancel;

  /// No description provided for @ppSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get ppSaved;

  /// No description provided for @ppSavedLocal.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. Cloud upload will retry later.'**
  String get ppSavedLocal;

  /// No description provided for @ppSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the photo'**
  String get ppSaveFailed;

  /// No description provided for @ppCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera'**
  String get ppCameraFailed;

  /// No description provided for @ppDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get ppDelete;

  /// No description provided for @ppDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo permanently?'**
  String get ppDeleteConfirm;

  /// No description provided for @ppDeleted.
  ///
  /// In en, this message translates to:
  /// **'Photo deleted'**
  String get ppDeleted;

  /// No description provided for @ppDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the photo'**
  String get ppDeleteFailed;

  /// No description provided for @ppGuestNote.
  ///
  /// In en, this message translates to:
  /// **'Guest mode: photos are kept on this device only.'**
  String get ppGuestNote;

  /// No description provided for @ppNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Take at least 2 photos to compare.'**
  String get ppNeedTwo;

  /// No description provided for @ppPickFirst.
  ///
  /// In en, this message translates to:
  /// **'First photo'**
  String get ppPickFirst;

  /// No description provided for @ppPickSecond.
  ///
  /// In en, this message translates to:
  /// **'Second photo'**
  String get ppPickSecond;

  /// No description provided for @ppSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Select photo'**
  String get ppSelectPhoto;

  /// No description provided for @ppPickBoth.
  ///
  /// In en, this message translates to:
  /// **'Select two different photos first.'**
  String get ppPickBoth;

  /// No description provided for @ppMetrics.
  ///
  /// In en, this message translates to:
  /// **'Body metrics'**
  String get ppMetrics;

  /// No description provided for @ppNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get ppNoData;

  /// No description provided for @ppBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get ppBmi;

  /// No description provided for @ppInvalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight between 20 and 400 kg'**
  String get ppInvalidWeight;

  /// No description provided for @ppInvalidHeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a height between 50 and 250 cm'**
  String get ppInvalidHeight;

  /// No description provided for @ppInvalidBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat must be between 1 and 70 %'**
  String get ppInvalidBodyFat;

  /// No description provided for @ppDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get ppDifference;

  /// No description provided for @ppPhotoDetail.
  ///
  /// In en, this message translates to:
  /// **'Photo detail'**
  String get ppPhotoDetail;

  /// No description provided for @ppSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing photos...'**
  String get ppSyncing;

  /// No description provided for @ppDate.
  ///
  /// In en, this message translates to:
  /// **'Date taken'**
  String get ppDate;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get authResetTitle;

  /// No description provided for @authResetHint.
  ///
  /// In en, this message translates to:
  /// **'Your account was moved. Enter a new password to continue.'**
  String get authResetHint;

  /// No description provided for @authResetNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authResetNew;

  /// No description provided for @authResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get authResetConfirm;

  /// No description provided for @authResetMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords must match and contain at least 8 characters.'**
  String get authResetMismatch;

  /// No description provided for @authResetSave.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get authResetSave;

  /// No description provided for @authResetCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get authResetCancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
