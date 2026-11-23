// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FitApp';

  @override
  String get tabExercises => 'Exercises';

  @override
  String get tabSchedule => 'Schedule';

  @override
  String get tabCoach => 'AI Coach';

  @override
  String get tabStats => 'Stats';

  @override
  String get retry => 'Try again';

  @override
  String get exercisesTitle => 'Daily Training';

  @override
  String get exercisesSubtitle => 'Explore exercises and improve your fitness';

  @override
  String get searchHint => 'Search exercises, muscle groups, equipment...';

  @override
  String get filterAll => 'All';

  @override
  String get filterCardio => 'Cardio';

  @override
  String get filterChest => 'Chest';

  @override
  String get filterBack => 'Back';

  @override
  String get filterWaist => 'Abs';

  @override
  String get filterUpperArms => 'Arms';

  @override
  String get filterUpperLegs => 'Legs';

  @override
  String loadError(String error) {
    return 'Failed to load data: $error';
  }

  @override
  String get noExercisesFound => 'No matching exercises found.';

  @override
  String muscleGroupLabel(String value) {
    return 'Muscle group: $value';
  }

  @override
  String targetLabel(String value) {
    return 'Target: $value';
  }

  @override
  String equipmentLabel(String value) {
    return 'Equipment: $value';
  }

  @override
  String secondaryMusclesLabel(String value) {
    return 'Secondary muscles: $value';
  }

  @override
  String get howToTitle => 'How to do it:';

  @override
  String get noInstructions => 'No instructions for this exercise yet.';

  @override
  String get viewDetails => 'View details';

  @override
  String get stepByStep => 'Step-by-step instructions';

  @override
  String get tips => 'Tips';

  @override
  String get addToSchedule => 'Add to schedule';

  @override
  String get scheduleAdded => 'Added to your schedule.';

  @override
  String get checkFormWithCamera => 'Check your form with the camera';

  @override
  String get poseNotSupported => 'Form check not available yet';

  @override
  String get categoryWaist => 'Abs / Waist';

  @override
  String get categoryUpperArms => 'Upper arms (biceps / triceps)';

  @override
  String get categoryLowerArms => 'Forearms';

  @override
  String get categoryUpperLegs => 'Thighs / Upper legs';

  @override
  String get categoryLowerLegs => 'Calves / Lower legs';

  @override
  String get categoryBack => 'Back';

  @override
  String get categoryChest => 'Chest';

  @override
  String get categoryShoulders => 'Shoulders';

  @override
  String get categoryCardio => 'Cardio';

  @override
  String get categoryNeck => 'Neck';

  @override
  String get equipmentBodyWeight => 'Body weight';

  @override
  String get equipmentDumbbell => 'Dumbbell';

  @override
  String get equipmentBarbell => 'Barbell';

  @override
  String get equipmentCable => 'Cable machine';

  @override
  String get equipmentLeverageMachine => 'Leverage machine';

  @override
  String get equipmentBand => 'Resistance band';

  @override
  String get equipmentSmithMachine => 'Smith machine';

  @override
  String get equipmentKettlebell => 'Kettlebell';

  @override
  String get equipmentWeighted => 'Added weight';

  @override
  String get equipmentStabilityBall => 'Stability ball';

  @override
  String get equipmentEzBarbell => 'EZ bar';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get scheduleSubtitle => 'Plan and track your workouts';

  @override
  String get scheduleEmpty => 'No workouts planned for this day.';

  @override
  String get addScheduleTitle => 'Add workout';

  @override
  String get markDone => 'Mark as done';

  @override
  String get unmarkDone => 'Mark as not done';

  @override
  String get delete => 'Delete';

  @override
  String setsReps(int sets, int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets',
      one: '1 set',
    );
    String _temp1 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps reps',
      one: '1 rep',
    );
    return '$_temp0 x $_temp1';
  }

  @override
  String get fieldExercise => 'Exercise';

  @override
  String get pickExercise => 'Choose an exercise';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldTime => 'Time';

  @override
  String get fieldSets => 'Sets';

  @override
  String get fieldReps => 'Reps';

  @override
  String decreaseField(String label) {
    return 'Decrease $label';
  }

  @override
  String increaseField(String label) {
    return 'Increase $label';
  }

  @override
  String get saveSchedule => 'Save';

  @override
  String get loadExercisesFailed => 'Could not load the exercise list.';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get statsTitle => 'Health & Stats';

  @override
  String get days7 => '7 days';

  @override
  String get days30 => '30 days';

  @override
  String get statSessions => 'Workouts';

  @override
  String get statReps => 'Reps';

  @override
  String get statMinutes => 'Minutes';

  @override
  String get repsPerDay => 'Reps per day';

  @override
  String get noSessionsInRange => 'No workouts in this period';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get noActivity =>
      'No activity yet. Complete an exercise to see it here.';

  @override
  String exerciseFallback(String id) {
    return 'Exercise $id';
  }

  @override
  String activitySummary(int reps, int sets) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$reps reps x $sets sets',
      one: '$reps reps x 1 set',
    );
    return '$_temp0';
  }

  @override
  String activitySummaryMinutes(int reps, int sets, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$reps reps x $sets sets - $minutes min',
      one: '$reps reps x 1 set - $minutes min',
    );
    return '$_temp0';
  }

  @override
  String loadWorkoutsError(String error) {
    return 'Could not load workout data: $error';
  }

  @override
  String get coachSuggestions => 'Suggestions from your coach';

  @override
  String actionEvent(String name) {
    return 'Action: $name';
  }

  @override
  String get themeTooltip => 'Appearance';

  @override
  String get themeSystem => 'Follow system';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTooltip => 'Language';

  @override
  String get languageSystem => 'Follow system';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get coachTitle => 'AI Coach assistant';

  @override
  String get coachGreeting =>
      'Hi! I\'m your AI Coach. Ask me about exercises or say \'recommend a workout\'!';

  @override
  String coachConnError(String error) {
    return 'Sorry, a connection error occurred: $error';
  }

  @override
  String get coachRecorded => 'AI Coach recorded your completed exercise!';

  @override
  String coachSaveFailed(String error) {
    return 'Could not save the workout: $error';
  }

  @override
  String get messageHint => 'Type a message...';

  @override
  String get send => 'Send';

  @override
  String poseError(String error) {
    return 'Error: $error';
  }

  @override
  String poseHud(int reps, int bad, int sets, String angle) {
    return 'Reps: $reps (bad form: $bad)   Sets: $sets   Angle: $angle°';
  }

  @override
  String get endSet => 'End set';

  @override
  String get submitResult => 'Submit result';

  @override
  String get submitted => 'Result submitted';

  @override
  String submitFailed(String error) {
    return 'Submit failed: $error';
  }

  @override
  String get poseCameraFront => 'Place the camera facing you head-on';

  @override
  String get poseCameraSide => 'Place the camera at your side (side view)';
}
