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
  /// **'FitApp'**
  String get appTitle;

  /// No description provided for @tabExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get tabExercises;

  /// No description provided for @tabSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get tabSchedule;

  /// No description provided for @tabCoach.
  ///
  /// In en, this message translates to:
  /// **'AI Coach'**
  String get tabCoach;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @exercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Training'**
  String get exercisesTitle;

  /// No description provided for @exercisesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore exercises and improve your fitness'**
  String get exercisesSubtitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises, muscle groups, equipment...'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get filterCardio;

  /// No description provided for @filterChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get filterChest;

  /// No description provided for @filterBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get filterBack;

  /// No description provided for @filterWaist.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get filterWaist;

  /// No description provided for @filterUpperArms.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get filterUpperArms;

  /// No description provided for @filterUpperLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get filterUpperLegs;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data: {error}'**
  String loadError(String error);

  /// No description provided for @noExercisesFound.
  ///
  /// In en, this message translates to:
  /// **'No matching exercises found.'**
  String get noExercisesFound;

  /// No description provided for @muscleGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Muscle group: {value}'**
  String muscleGroupLabel(String value);

  /// No description provided for @targetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target: {value}'**
  String targetLabel(String value);

  /// No description provided for @equipmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment: {value}'**
  String equipmentLabel(String value);

  /// No description provided for @secondaryMusclesLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary muscles: {value}'**
  String secondaryMusclesLabel(String value);

  /// No description provided for @howToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to do it:'**
  String get howToTitle;

  /// No description provided for @noInstructions.
  ///
  /// In en, this message translates to:
  /// **'No instructions for this exercise yet.'**
  String get noInstructions;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @stepByStep.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step instructions'**
  String get stepByStep;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @addToSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add to schedule'**
  String get addToSchedule;

  /// No description provided for @scheduleAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to your schedule.'**
  String get scheduleAdded;

  /// No description provided for @checkFormWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Check your form with the camera'**
  String get checkFormWithCamera;

  /// No description provided for @poseNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Form check not available yet'**
  String get poseNotSupported;

  /// No description provided for @categoryWaist.
  ///
  /// In en, this message translates to:
  /// **'Abs / Waist'**
  String get categoryWaist;

  /// No description provided for @categoryUpperArms.
  ///
  /// In en, this message translates to:
  /// **'Upper arms (biceps / triceps)'**
  String get categoryUpperArms;

  /// No description provided for @categoryLowerArms.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get categoryLowerArms;

  /// No description provided for @categoryUpperLegs.
  ///
  /// In en, this message translates to:
  /// **'Thighs / Upper legs'**
  String get categoryUpperLegs;

  /// No description provided for @categoryLowerLegs.
  ///
  /// In en, this message translates to:
  /// **'Calves / Lower legs'**
  String get categoryLowerLegs;

  /// No description provided for @categoryBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get categoryBack;

  /// No description provided for @categoryChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get categoryChest;

  /// No description provided for @categoryShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get categoryShoulders;

  /// No description provided for @categoryCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get categoryCardio;

  /// No description provided for @categoryNeck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get categoryNeck;

  /// No description provided for @equipmentBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Body weight'**
  String get equipmentBodyWeight;

  /// No description provided for @equipmentDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell'**
  String get equipmentDumbbell;

  /// No description provided for @equipmentBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get equipmentBarbell;

  /// No description provided for @equipmentCable.
  ///
  /// In en, this message translates to:
  /// **'Cable machine'**
  String get equipmentCable;

  /// No description provided for @equipmentLeverageMachine.
  ///
  /// In en, this message translates to:
  /// **'Leverage machine'**
  String get equipmentLeverageMachine;

  /// No description provided for @equipmentBand.
  ///
  /// In en, this message translates to:
  /// **'Resistance band'**
  String get equipmentBand;

  /// No description provided for @equipmentSmithMachine.
  ///
  /// In en, this message translates to:
  /// **'Smith machine'**
  String get equipmentSmithMachine;

  /// No description provided for @equipmentKettlebell.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell'**
  String get equipmentKettlebell;

  /// No description provided for @equipmentWeighted.
  ///
  /// In en, this message translates to:
  /// **'Added weight'**
  String get equipmentWeighted;

  /// No description provided for @equipmentStabilityBall.
  ///
  /// In en, this message translates to:
  /// **'Stability ball'**
  String get equipmentStabilityBall;

  /// No description provided for @equipmentEzBarbell.
  ///
  /// In en, this message translates to:
  /// **'EZ bar'**
  String get equipmentEzBarbell;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan and track your workouts'**
  String get scheduleSubtitle;

  /// No description provided for @scheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No workouts planned for this day.'**
  String get scheduleEmpty;

  /// No description provided for @addScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add workout'**
  String get addScheduleTitle;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get markDone;

  /// No description provided for @unmarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get unmarkDone;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @setsReps.
  ///
  /// In en, this message translates to:
  /// **'{sets, plural, =1{1 set} other{{sets} sets}} x {reps, plural, =1{1 rep} other{{reps} reps}}'**
  String setsReps(int sets, int reps);

  /// No description provided for @fieldExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get fieldExercise;

  /// No description provided for @pickExercise.
  ///
  /// In en, this message translates to:
  /// **'Choose an exercise'**
  String get pickExercise;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @fieldTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get fieldTime;

  /// No description provided for @fieldSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get fieldSets;

  /// No description provided for @fieldReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get fieldReps;

  /// No description provided for @decreaseField.
  ///
  /// In en, this message translates to:
  /// **'Decrease {label}'**
  String decreaseField(String label);

  /// No description provided for @increaseField.
  ///
  /// In en, this message translates to:
  /// **'Increase {label}'**
  String increaseField(String label);

  /// No description provided for @saveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveSchedule;

  /// No description provided for @loadExercisesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the exercise list.'**
  String get loadExercisesFailed;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health & Stats'**
  String get statsTitle;

  /// No description provided for @days7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get days7;

  /// No description provided for @days30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get days30;

  /// No description provided for @statSessions.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get statSessions;

  /// No description provided for @statReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get statReps;

  /// No description provided for @statMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get statMinutes;

  /// No description provided for @repsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Reps per day'**
  String get repsPerDay;

  /// No description provided for @noSessionsInRange.
  ///
  /// In en, this message translates to:
  /// **'No workouts in this period'**
  String get noSessionsInRange;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet. Complete an exercise to see it here.'**
  String get noActivity;

  /// No description provided for @exerciseFallback.
  ///
  /// In en, this message translates to:
  /// **'Exercise {id}'**
  String exerciseFallback(String id);

  /// No description provided for @activitySummary.
  ///
  /// In en, this message translates to:
  /// **'{sets, plural, =1{{reps} reps x 1 set} other{{reps} reps x {sets} sets}}'**
  String activitySummary(int reps, int sets);

  /// No description provided for @activitySummaryMinutes.
  ///
  /// In en, this message translates to:
  /// **'{sets, plural, =1{{reps} reps x 1 set - {minutes} min} other{{reps} reps x {sets} sets - {minutes} min}}'**
  String activitySummaryMinutes(int reps, int sets, int minutes);

  /// No description provided for @loadWorkoutsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load workout data: {error}'**
  String loadWorkoutsError(String error);

  /// No description provided for @coachSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions from your coach'**
  String get coachSuggestions;

  /// No description provided for @actionEvent.
  ///
  /// In en, this message translates to:
  /// **'Action: {name}'**
  String actionEvent(String name);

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

  /// No description provided for @coachTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Coach assistant'**
  String get coachTitle;

  /// No description provided for @coachGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi! I\'m your AI Coach. Ask me about exercises or say \'recommend a workout\'!'**
  String get coachGreeting;

  /// No description provided for @coachConnError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, a connection error occurred: {error}'**
  String coachConnError(String error);

  /// No description provided for @coachRecorded.
  ///
  /// In en, this message translates to:
  /// **'AI Coach recorded your completed exercise!'**
  String get coachRecorded;

  /// No description provided for @coachSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the workout: {error}'**
  String coachSaveFailed(String error);

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get messageHint;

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
