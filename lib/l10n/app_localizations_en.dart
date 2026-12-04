// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FitAPP';

  @override
  String get retry => 'Try again';

  @override
  String get tips => 'Tips';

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

  @override
  String get kitWorkAddSchedule => 'Add Schedule';

  @override
  String get kitWorkTime => 'Time';

  @override
  String get kitWorkDetails => 'Details Workout';

  @override
  String get kitWorkChooseWorkout => 'Choose Workout';

  @override
  String get kitWorkUpperbody => 'Upperbody';

  @override
  String get kitWorkDifficulty => 'Difficulty';

  @override
  String get kitWorkBeginner => 'Beginner';

  @override
  String get kitWorkCustomReps => 'Custom Repetitions';

  @override
  String get kitWorkCustomWeights => 'Custom Weights';

  @override
  String get kitWorkSave => 'Save';

  @override
  String get kitWorkStep1Title => 'Spread Your Arms';

  @override
  String get kitWorkStep1Detail =>
      'To make the gestures feel more relaxed, stretch your arms as you start this movement. No bending of hands.';

  @override
  String get kitWorkStep2Title => 'Rest at The Toe';

  @override
  String get kitWorkStep2Detail =>
      'The basis of this movement is jumping. Now, what needs to be considered is that you have to use the tips of your feet';

  @override
  String get kitWorkStep3Title => 'Adjust Foot Movement';

  @override
  String get kitWorkStep3Detail =>
      'Jumping Jack is not just an ordinary jump. But, you also have to pay close attention to leg movements.';

  @override
  String get kitWorkStep4Title => 'Clapping Both Hands';

  @override
  String get kitWorkStep4Detail =>
      'This cannot be taken lightly. You see, without realizing it, the clapping of your hands helps you to keep your rhythm while doing the Jumping Jack';

  @override
  String get kitWorkEasyCalories => 'Easy | 390 Calories Burn';

  @override
  String get kitWorkDescriptions => 'Descriptions';

  @override
  String get kitWorkJumpingJackDesc =>
      'A jumping jack, also known as a star jump and called a side-straddle hop in the US military, is a physical jumping exercise performed by jumping to a position with the legs spread wide A jumping jack, also known as a star jump and called a side-straddle hop in the US military, is a physical jumping exercise performed by jumping to a position with the legs spread wide';

  @override
  String get kitWorkReadMore => ' Read More ...';

  @override
  String get kitWorkReadLess => ' Read Less';

  @override
  String get kitWorkHowTo => 'How To Do It';

  @override
  String kitWorkSetsCount(int n) {
    return '$n Sets';
  }

  @override
  String kitWorkCaloriesBurn(int n) {
    return '$n Calories Burn';
  }

  @override
  String get kitWorkTimes => 'times';

  @override
  String get kitWorkFullbody => 'Fullbody Workout';

  @override
  String get kitWorkUpperbodyWorkout => 'Upperbody Workout';

  @override
  String get kitWorkLowerbodyWorkout => 'Lowerbody Workout';

  @override
  String get kitWorkAbWorkout => 'Ab Workout';

  @override
  String get kitWorkTodayTime => 'Today, 03:00pm';

  @override
  String get kitWorkJuneTime => 'June 05, 02:00pm';

  @override
  String get kitWorkBarbell => 'Barbell';

  @override
  String get kitWorkSkippingRope => 'Skipping Rope';

  @override
  String get kitWorkBottle => 'Bottle 1 Liters';

  @override
  String kitWorkSetN(int n) {
    return 'Set $n';
  }

  @override
  String get kitWorkWarmUp => 'Warm Up';

  @override
  String get kitWorkJumpingJack => 'Jumping Jack';

  @override
  String get kitWorkSkipping => 'Skipping';

  @override
  String get kitWorkSquats => 'Squats';

  @override
  String get kitWorkArmRaises => 'Arm Raises';

  @override
  String get kitWorkRestDrink => 'Rest and Drink';

  @override
  String get kitWorkScheduleWorkout => 'Schedule Workout';

  @override
  String get kitWorkYoullNeed => 'You\'ll Need';

  @override
  String kitWorkItemsCount(int n) {
    return '$n Items';
  }

  @override
  String get kitWorkExercises => 'Exercises';

  @override
  String get kitWorkStartWorkout => 'Start Workout';

  @override
  String kitWorkExercisesCount(int n) {
    return '$n Exercises';
  }

  @override
  String kitWorkMinsShort(int n) {
    return '${n}mins';
  }

  @override
  String get kitWorkTrackerTitle => 'Workout Tracker';

  @override
  String kitWorkMinsAgo(int n) {
    return '$n mins ago';
  }

  @override
  String get kitWorkDailySchedule => 'Daily Workout Schedule';

  @override
  String get kitWorkCheck => 'Check';

  @override
  String get kitWorkUpcoming => 'Upcoming Workout';

  @override
  String get kitWorkSeeMore => 'See More';

  @override
  String get kitWorkWhatTrain => 'What Do You Want to Train';

  @override
  String get kitWorkDaySun => 'Sun';

  @override
  String get kitWorkDayMon => 'Mon';

  @override
  String get kitWorkDayTue => 'Tue';

  @override
  String get kitWorkDayWed => 'Wed';

  @override
  String get kitWorkDayThu => 'Thu';

  @override
  String get kitWorkDayFri => 'Fri';

  @override
  String get kitWorkDaySat => 'Sat';

  @override
  String get kitWorkScheduleTitle => 'Workout Schedule';

  @override
  String get kitWorkMarkDone => 'Mark Done';

  @override
  String get kitActTitle => 'Activity Tracker';

  @override
  String get kitActTodayTarget => 'Today Target';

  @override
  String get kitActWater => 'Water Intake';

  @override
  String get kitActSteps => 'Foot Steps';

  @override
  String get kitActProgress => 'Activity Progress';

  @override
  String get kitActWeekly => 'Weekly';

  @override
  String get kitActMonthly => 'Monthly';

  @override
  String get kitActLatestWorkout => 'Latest Workout';

  @override
  String get kitActSeeMore => 'See More';

  @override
  String get kitActDrinkWater => 'Drinking 300ml Water';

  @override
  String get kitActSnack => 'Eat Snack (Fitbar)';

  @override
  String get kitActMinAgo => 'About 1 minutes ago';

  @override
  String get kitActHoursAgo => 'About 3 hours ago';

  @override
  String get kitActDaySun => 'Sun';

  @override
  String get kitActDayMon => 'Mon';

  @override
  String get kitActDayTue => 'Tue';

  @override
  String get kitActDayWed => 'Wed';

  @override
  String get kitActDayThu => 'Thu';

  @override
  String get kitActDayFri => 'Fri';

  @override
  String get kitActDaySat => 'Sat';

  @override
  String get kitActLongMon => 'Monday';

  @override
  String get kitActLongTue => 'Tuesday';

  @override
  String get kitActLongWed => 'Wednesday';

  @override
  String get kitActLongThu => 'Thursday';

  @override
  String get kitActLongFri => 'Friday';

  @override
  String get kitActLongSat => 'Saturday';

  @override
  String get kitActLongSun => 'Sunday';

  @override
  String get kitNotifTitle => 'Notification';

  @override
  String get kitNotif1 => 'Hey, it’s time for lunch';

  @override
  String get kitNotif1Time => 'About 1 minutes ago';

  @override
  String get kitNotif2 => 'Don’t miss your lowerbody workout';

  @override
  String get kitNotif3 => 'Hey, let’s add some meals for your b';

  @override
  String get kitNotifHoursAgo => 'About 3 hours ago';

  @override
  String get kitNotif4 => 'Congratulations, You have finished A..';

  @override
  String get kitNotif4Time => '29 May';

  @override
  String get kitNotif6 => 'Ups, You have missed your Lowerbo...';

  @override
  String get kitNotifApr8 => '8 April';

  @override
  String get kitFinishedTitle =>
      'Congratulations, You Have Finished Your Workout';

  @override
  String get kitFinishedQuote =>
      'Exercises is king and nutrition is queen. Combine the two and you will have a kingdom';

  @override
  String get kitFinishedBack => 'Back To Home';

  @override
  String get kitTabHome => 'Home';

  @override
  String get kitTabActivity => 'Activity';

  @override
  String get kitTabPhoto => 'Photo';

  @override
  String get kitTabProfile => 'Profile';

  @override
  String get kitTabWorkoutTracker => 'Workout Tracker';

  @override
  String get kitTabMealPlanner => 'Meal Planner';

  @override
  String get kitTabSleepTracker => 'Sleep Tracker';

  @override
  String get kitOnbTitle1 => 'Track Your Goal';

  @override
  String get kitOnbSub1 =>
      'Don\'t worry if you have trouble determining your goals, We can help you determine your goals and track your goals';

  @override
  String get kitOnbTitle2 => 'Get Burn';

  @override
  String get kitOnbSub2 =>
      'Let’s keep burning, to achive yours goals, it hurts only temporarily, if you give up now you will be in pain forever';

  @override
  String get kitOnbTitle3 => 'Eat Well';

  @override
  String get kitOnbSub3 =>
      'Let\'s start a healthy lifestyle with us, we can determine your diet every day. healthy eating is fun';

  @override
  String get kitOnbTitle4 => 'Improve Sleep\nQuality';

  @override
  String get kitOnbSub4 =>
      'Improve the quality of your sleep with us, good quality sleep can bring a good mood in the morning';

  @override
  String get kitOnbFitness => 'Fitness';

  @override
  String get kitOnbTagline => 'Everybody Can Train';

  @override
  String get kitOnbGetStarted => 'Get Started';

  @override
  String get kitCommonSelect => 'Select';

  @override
  String get kitCommonView => 'View';

  @override
  String get kitCommonViewMore => 'View More';

  @override
  String get kitCommonToday => 'Today';

  @override
  String get kitCommonTomorrow => 'Tomorrow';

  @override
  String get kitCommonYesterday => 'Yesterday';

  @override
  String get kitAuthHey => 'Hey there,';

  @override
  String get kitAuthWelcomeBack => 'Welcome Back';

  @override
  String get kitAuthEmail => 'Email';

  @override
  String get kitAuthPassword => 'Password';

  @override
  String get kitAuthForgot => 'Forgot your password?';

  @override
  String get kitAuthLogin => 'Login';

  @override
  String get kitAuthOr => '  Or  ';

  @override
  String get kitAuthNoAccount => 'Don’t have an account yet? ';

  @override
  String get kitAuthRegister => 'Register';

  @override
  String get kitAuthCreate => 'Create an Account';

  @override
  String get kitAuthFirstName => 'First Name';

  @override
  String get kitAuthLastName => 'Last Name';

  @override
  String get kitAuthTerms =>
      'By continuing you accept our Privacy Policy and\nTerm of Use';

  @override
  String get kitAuthHaveAccount => 'Already have an account? ';

  @override
  String get kitAuthCompleteTitle => 'Let’s complete your profile';

  @override
  String get kitAuthCompleteSub => 'It will help us to know more about you!';

  @override
  String get kitAuthMale => 'Male';

  @override
  String get kitAuthFemale => 'Female';

  @override
  String get kitAuthChooseGender => 'Choose Gender';

  @override
  String get kitAuthDob => 'Date of Birth';

  @override
  String get kitAuthWeight => 'Your Weight';

  @override
  String get kitAuthHeight => 'Your Height';

  @override
  String get kitAuthKg => 'KG';

  @override
  String get kitAuthCm => 'CM';

  @override
  String get kitAuthNext => 'Next >';

  @override
  String get kitAuthWelcomeName => 'Welcome, Stefani';

  @override
  String get kitAuthAllSet =>
      'You are all set now, let’s reach your\ngoals together with us';

  @override
  String get kitAuthGoHome => 'Go To Home';

  @override
  String get kitAuthGoal1 => 'Improve Shape';

  @override
  String get kitAuthGoal1Sub =>
      'I have a low amount of body fat\nand need / want to build more\nmuscle';

  @override
  String get kitAuthGoal2 => 'Lean & Tone';

  @override
  String get kitAuthGoal2Sub =>
      'I’m “skinny fat”. look thin but have\nno shape. I want to add learn\nmuscle in the right way';

  @override
  String get kitAuthGoal3 => 'Lose a Fat';

  @override
  String get kitAuthGoal3Sub =>
      'I have over 20 lbs to lose. I want to\ndrop all this fat and gain muscle\nmass';

  @override
  String get kitAuthGoalQ => 'What is your goal ?';

  @override
  String get kitAuthGoalHelp =>
      'It will help us to choose a best\nprogram for you';

  @override
  String get kitAuthConfirm => 'Confirm';

  @override
  String kitCommonStep(String no) {
    return 'Step $no';
  }

  @override
  String get kitMealPlannerTitle => 'Meal Planner';

  @override
  String get kitMealNutritions => 'Meal Nutritions';

  @override
  String get kitMealWeekly => 'Weekly';

  @override
  String get kitMealMonthly => 'Monthly';

  @override
  String kitMealMinsAgo(int n) {
    return '$n mins ago';
  }

  @override
  String get kitMealDailySchedule => 'Daily Meal Schedule';

  @override
  String get kitMealCheck => 'Check';

  @override
  String get kitMealTodayMeals => 'Today Meals';

  @override
  String get kitMealBreakfast => 'Breakfast';

  @override
  String get kitMealLunch => 'Lunch';

  @override
  String get kitMealDinner => 'Dinner';

  @override
  String get kitMealSnack => 'Snack';

  @override
  String get kitMealSnacks => 'Snacks';

  @override
  String get kitMealDessert => 'Dessert';

  @override
  String kitMealFoodsCount(int n) {
    return '$n+ Foods';
  }

  @override
  String get kitMealFindSomething => 'Find Something to Eat';

  @override
  String get kitMealSun => 'Sun';

  @override
  String get kitSleepSun => 'Sun';

  @override
  String get kitMealMon => 'Mon';

  @override
  String get kitSleepMon => 'Mon';

  @override
  String get kitMealTue => 'Tue';

  @override
  String get kitSleepTue => 'Tue';

  @override
  String get kitMealWed => 'Wed';

  @override
  String get kitSleepWed => 'Wed';

  @override
  String get kitMealThu => 'Thu';

  @override
  String get kitSleepThu => 'Thu';

  @override
  String get kitMealFri => 'Fri';

  @override
  String get kitSleepFri => 'Fri';

  @override
  String get kitMealSat => 'Sat';

  @override
  String get kitSleepSat => 'Sat';

  @override
  String get kitMealSearchPancake => 'Search Pancake';

  @override
  String get kitMealCategory => 'Category';

  @override
  String get kitMealRecommendation => 'Recommendation\nfor Diet';

  @override
  String get kitMealPopular => 'Popular';

  @override
  String get kitMealScheduleTitle => 'Meal Schedule';

  @override
  String kitMealItemsCalories(int n, int cal) {
    return '$n Items | $cal calories';
  }

  @override
  String get kitMealTodayNutritions => 'Today Meal Nutritions';

  @override
  String get kitMealCalories => 'Calories';

  @override
  String get kitMealProteins => 'Proteins';

  @override
  String get kitMealFats => 'Fats';

  @override
  String get kitMealCarbo => 'Carbo';

  @override
  String get kitFoodSalmonNigiri => 'Salmon Nigiri';

  @override
  String get kitFoodLowfatMilk => 'Lowfat Milk';

  @override
  String get kitFoodSalad => 'Salad';

  @override
  String get kitFoodCake => 'Cake';

  @override
  String get kitFoodPie => 'Pie';

  @override
  String get kitFoodSmoothies => 'Smoothies';

  @override
  String get kitFoodBlueberryPancake => 'Blueberry Pancake';

  @override
  String get kitFoodHoneyPancake => 'Honey Pancake';

  @override
  String get kitFoodCanaiBread => 'Canai Bread';

  @override
  String get kitFoodMedium => 'Medium';

  @override
  String get kitFoodEasy => 'Easy';

  @override
  String get kitFoodCoffee => 'Coffee';

  @override
  String get kitFoodChickenSteak => 'Chicken Steak';

  @override
  String get kitFoodMilk => 'Milk';

  @override
  String get kitFoodOrange => 'Orange';

  @override
  String get kitFoodApplePie => 'Apple Pie';

  @override
  String get kitFoodOatmeal => 'Oatmeal';

  @override
  String get kitFoodWheatFlour => 'Wheat Flour';

  @override
  String get kitFoodSugar => 'Sugar';

  @override
  String get kitFoodBakingSoda => 'Baking Soda';

  @override
  String get kitFoodEggs => 'Eggs';

  @override
  String get kitFoodNutrition => 'Nutrition';

  @override
  String get kitFoodDescriptions => 'Descriptions';

  @override
  String get kitFoodReadMore => 'Read More ...';

  @override
  String get kitFoodReadLess => 'Read Less';

  @override
  String get kitFoodIngredientsTitle => 'Ingredients That You\nWill Need';

  @override
  String get kitFoodStepByStep => 'Step by Step';

  @override
  String get kitFoodStep1 => 'Prepare all of the ingredients that needed';

  @override
  String get kitFoodStep2 => 'Mix flour, sugar, salt, and baking powder';

  @override
  String get kitFoodStep3 =>
      'In a separate bowl, mix the eggs and liquid milk until blended';

  @override
  String get kitFoodStep4 =>
      'Pour the egg and milk mixture into the dry ingredients and stir until smooth';

  @override
  String get kitFoodDescription =>
      'Pancakes are a favorite breakfast for many people, and who can resist them? Especially with a splash of real honey on top, everyone loves that! Besides being delicious, they are quick to make and easy to customize with your favorite toppings.';

  @override
  String kitFoodMins(int n) {
    return '${n}mins';
  }

  @override
  String kitFoodFats(int n) {
    return '${n}g fats';
  }

  @override
  String kitFoodProteins(int n) {
    return '${n}g proteins';
  }

  @override
  String kitFoodCarbo(int n) {
    return '${n}g carbo';
  }

  @override
  String kitFoodGrams(int n) {
    return '${n}grm';
  }

  @override
  String kitFoodTbsp(int n) {
    return '$n tbsp';
  }

  @override
  String kitFoodTsp(int n) {
    return '${n}tsp';
  }

  @override
  String kitFoodEggCount(int n) {
    return '$n items';
  }

  @override
  String kitFoodItemsHeader(int n) {
    return '$n Items';
  }

  @override
  String kitFoodStepsHeader(int n) {
    return '$n Steps';
  }

  @override
  String kitFoodBy(String name) {
    return 'by $name';
  }

  @override
  String kitFoodAddToMeal(String meal) {
    return 'Add to $meal Meal';
  }

  @override
  String get kitSleepTrackerTitle => 'Sleep Tracker';

  @override
  String kitSleepHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get kitSleepLastNight => 'Last Night Sleep';

  @override
  String get kitSleepLastNightValue => '8h 20m';

  @override
  String get kitSleepDaily => 'Daily Sleep Schedule';

  @override
  String get kitSleepCheck => 'Check';

  @override
  String get kitSleepTodaySchedule => 'Today Schedule';

  @override
  String get kitSleepBedtime => 'Bedtime';

  @override
  String get kitSleepAlarm => 'Alarm';

  @override
  String kitSleepInDuration(int h, int m) {
    return 'in ${h}hours ${m}minutes';
  }

  @override
  String kitSleepHm(int h, int m) {
    return '${h}hours ${m}minutes';
  }

  @override
  String get kitSleepScheduleTitle => 'Sleep Schedule';

  @override
  String get kitSleepIdeal => 'Ideal Hours for Sleep';

  @override
  String get kitSleepLearnMore => 'Learn More';

  @override
  String get kitSleepYourSchedule => 'Your Schedule';

  @override
  String kitSleepTonight(int h, int m) {
    return 'You will get ${h}hours ${m}minutes\nfor tonight';
  }

  @override
  String get kitSleepAddAlarm => 'Add Alarm';

  @override
  String get kitSleepHoursOfSleep => 'Hours of sleep';

  @override
  String get kitSleepRepeat => 'Repeat';

  @override
  String get kitSleepMonToFri => 'Mon to Fri';

  @override
  String get kitSleepVibrate => 'Vibrate When Alarm Sound';

  @override
  String get kitSleepAdd => 'Add';

  @override
  String get kitPhotoTitle => 'Progress Photo';

  @override
  String get kitPhotoReminder => 'Reminder!';

  @override
  String get kitPhotoNext => 'Next Photos Fall On July 08';

  @override
  String get kitPhotoTrack => 'Track Your Progress Each\nMonth With Photo';

  @override
  String get kitPhotoLearnMore => 'Learn More';

  @override
  String get kitPhotoCompareMy => 'Compare my Photo';

  @override
  String get kitPhotoCompare => 'Compare';

  @override
  String get kitPhotoGallery => 'Gallery';

  @override
  String get kitPhotoSeeMore => 'See more';

  @override
  String get kitPhotoDate1 => '2 June';

  @override
  String get kitPhotoDate2 => '5 May';

  @override
  String get kitPhotoComparison => 'Comparison';

  @override
  String get kitPhotoSelectMonth1 => 'Select Month 1';

  @override
  String get kitPhotoSelectMonth2 => 'Select Month 2';

  @override
  String get kitPhotoSelectMonth => 'Select Month';

  @override
  String get kitPhotoResult => 'Result';

  @override
  String get kitPhotoPhoto => 'Photo';

  @override
  String get kitPhotoStatistic => 'Statistic';

  @override
  String get kitPhotoAvgProgress => 'Average Progress';

  @override
  String get kitPhotoGood => 'Good';

  @override
  String get kitPhotoFront => 'Front Facing';

  @override
  String get kitPhotoBack => 'Back Facing';

  @override
  String get kitPhotoLeft => 'Left Facing';

  @override
  String get kitPhotoRight => 'Right Facing';

  @override
  String get kitPhotoLoseWeight => 'Lose Weight';

  @override
  String get kitPhotoHeight => 'Height Increase';

  @override
  String get kitPhotoMuscle => 'Muscle Mass Increase';

  @override
  String get kitPhotoAbs => 'Abs';

  @override
  String get kitPhotoBackHome => 'Back to Home';

  @override
  String kitPhotoMinsAgo(int n) {
    return '$n mins ago';
  }

  @override
  String get kitPhotoMonth1 => 'January';

  @override
  String get kitPhotoMs1 => 'Jan';

  @override
  String get kitPhotoMonth2 => 'February';

  @override
  String get kitPhotoMs2 => 'Feb';

  @override
  String get kitPhotoMonth3 => 'March';

  @override
  String get kitPhotoMs3 => 'Mar';

  @override
  String get kitPhotoMonth4 => 'April';

  @override
  String get kitPhotoMs4 => 'Apr';

  @override
  String get kitPhotoMonth5 => 'May';

  @override
  String get kitPhotoMs5 => 'May';

  @override
  String get kitPhotoMonth6 => 'June';

  @override
  String get kitPhotoMs6 => 'Jun';

  @override
  String get kitPhotoMonth7 => 'July';

  @override
  String get kitPhotoMs7 => 'Jul';

  @override
  String get kitPhotoMonth8 => 'August';

  @override
  String get kitPhotoMonth9 => 'September';

  @override
  String get kitPhotoMonth10 => 'October';

  @override
  String get kitPhotoMonth11 => 'November';

  @override
  String get kitPhotoMonth12 => 'December';

  @override
  String get kitHomeWelcomeBack => 'Welcome Back,';

  @override
  String get kitHomeBmi => 'BMI (Body Mass Index)';

  @override
  String get kitHomeNormalWeight => 'You have a normal weight';

  @override
  String get kitHomeTodayTarget => 'Today Target';

  @override
  String get kitHomeCheck => 'Check';

  @override
  String get kitHomeActivityStatus => 'Activity Status';

  @override
  String get kitHomeHeartRate => 'Heart Rate';

  @override
  String get kitHomeWaterIntake => 'Water Intake';

  @override
  String get kitHomeWaterTotal => '4 Liters';

  @override
  String get kitHomeRealtime => 'Real time updates';

  @override
  String get kitHomeWaterNow => '4pm - now';

  @override
  String get kitHomeSleep => 'Sleep';

  @override
  String get kitHomeSleepValue => '8h 20m';

  @override
  String get kitHomeCalories => 'Calories';

  @override
  String get kitHomeCalLeft => '230kCal\nleft';

  @override
  String get kitHomeWorkoutProgress => 'Workout Progress';

  @override
  String get kitHomeWeekly => 'Weekly';

  @override
  String get kitHomeMonthly => 'Monthly';

  @override
  String get kitHomeLatestWorkout => 'Latest Workout';

  @override
  String get kitHomeSeeMore => 'See More';

  @override
  String get kitHomeWorkoutFull => 'Full Body Workout';

  @override
  String get kitHomeWorkoutLower => 'Lower Body Workout';

  @override
  String get kitHomeWorkoutAb => 'Ab Workout';

  @override
  String get kitHomeSun => 'Sun';

  @override
  String get kitHomeMon => 'Mon';

  @override
  String get kitHomeTue => 'Tue';

  @override
  String get kitHomeWed => 'Wed';

  @override
  String get kitHomeThu => 'Thu';

  @override
  String get kitHomeFri => 'Fri';

  @override
  String get kitHomeSat => 'Sat';

  @override
  String kitHomeMinsAgo(int n) {
    return '$n mins ago';
  }

  @override
  String kitCommonWorkoutMeta(String kcal, String time) {
    return '$kcal Calories Burn | ${time}minutes';
  }

  @override
  String get kitProfilePersonal => 'Personal Data';

  @override
  String get kitProfileAchievement => 'Achievement';

  @override
  String get kitProfileActivityHistory => 'Activity History';

  @override
  String get kitProfileWorkoutProgress => 'Workout Progress';

  @override
  String get kitProfileContact => 'Contact Us';

  @override
  String get kitProfilePrivacy => 'Privacy Policy';

  @override
  String get kitProfileSetting => 'Setting';

  @override
  String get kitProfileProgram => 'Lose a Fat Program';

  @override
  String get kitProfileEdit => 'Edit';

  @override
  String get kitProfileHeight => 'Height';

  @override
  String get kitProfileWeight => 'Weight';

  @override
  String get kitProfileAge => 'Age';

  @override
  String get kitProfileAccount => 'Account';

  @override
  String get kitProfileNotification => 'Notification';

  @override
  String get kitProfilePopup => 'Pop-up Notification';

  @override
  String get kitProfileOther => 'Other';

  @override
  String get kitProfileLanguage => 'Language';

  @override
  String get kitProfileLangSystem => 'System';

  @override
  String get kitProfileLangVi => 'Tiếng Việt';

  @override
  String get kitProfileLangEn => 'English';

  @override
  String get schedEmptyDay => 'No workouts scheduled for this day';

  @override
  String get schedPickExercise => 'Choose an exercise';

  @override
  String get schedSearchHint => 'Search exercises';

  @override
  String get schedNoResults => 'No exercises found';

  @override
  String get schedNotChosen => 'Not chosen';

  @override
  String get schedDiffEasy => 'Easy';

  @override
  String get schedDiffMedium => 'Medium';

  @override
  String get schedDiffHard => 'Hard';

  @override
  String get schedSets => 'Sets';

  @override
  String get schedReps => 'Reps';

  @override
  String schedSetsReps(int sets, int reps) {
    return '$sets sets x $reps reps';
  }

  @override
  String get schedPickFirst => 'Please choose an exercise first';

  @override
  String get schedSaved => 'Schedule saved';

  @override
  String get schedMarkUndone => 'Mark Not Done';

  @override
  String get schedDeleteTitle => 'Delete this workout?';

  @override
  String get schedDelete => 'Delete';

  @override
  String get schedCancel => 'Cancel';

  @override
  String get schedLoadFailed => 'Could not load exercises';

  @override
  String get actAgoNow => 'Just now';

  @override
  String actAgoMin(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String actAgoHour(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String actAgoDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String actSetsReps(int sets, int reps) {
    return '$sets sets x $reps reps';
  }

  @override
  String get actNoWorkout => 'No workouts yet';

  @override
  String get actNoNotif => 'No notifications yet';

  @override
  String get actExercise => 'Exercise';

  @override
  String get actSets => 'Sets';

  @override
  String get actReps => 'Reps per set';

  @override
  String get actDuration => 'Duration';

  @override
  String actDurationValue(int m, int s) {
    return '$m min $s s';
  }

  @override
  String get actCompletedAt => 'Completed at';

  @override
  String get actCaloriesEst => 'Calories (estimate)';

  @override
  String actTotalReps(int n) {
    return '$n reps';
  }

  @override
  String get progLoadError => 'Could not load exercises';

  @override
  String get progRetry => 'Retry';

  @override
  String get progEmpty => 'No exercises available';

  @override
  String get progSaved => 'Workout saved';

  @override
  String get progSaveFailed => 'Could not save workout. Check your connection.';

  @override
  String get progCheckCamera => 'Check form with camera';

  @override
  String get progSetsLabel => 'Sets';

  @override
  String get progRepsLabel => 'Reps';

  @override
  String progKcalEstimate(int n) {
    return 'About $n kcal (estimate)';
  }

  @override
  String get progNoVideo => 'No demo video yet';

  @override
  String get progNoSteps => 'No step-by-step guide for this exercise';

  @override
  String progMuscleEquip(String target, String equipment) {
    return '$target | $equipment';
  }

  @override
  String progDetailInfo(int count, int mins) {
    return '$count exercises | $mins mins';
  }

  @override
  String get profName => 'Name';

  @override
  String get profGender => 'Gender';

  @override
  String get profMale => 'Male';

  @override
  String get profFemale => 'Female';

  @override
  String get profOther => 'Other';

  @override
  String get profBirthYear => 'Birth year';

  @override
  String get profGoal => 'Goal';

  @override
  String get profGoalLose => 'Lose fat';

  @override
  String get profGoalMuscle => 'Build muscle';

  @override
  String get profGoalFit => 'Stay fit';

  @override
  String get profErrHeight => 'Height must be 50-250 cm';

  @override
  String get profErrWeight => 'Weight must be 20-400 kg';

  @override
  String get profErrYear => 'Birth year is not valid';

  @override
  String get profSaved => 'Profile saved';

  @override
  String get profLoadFailed => 'Could not load data. Is the backend running?';

  @override
  String get profRetry => 'Retry';

  @override
  String get profNoHistory => 'No workouts yet';

  @override
  String get profCopy => 'Copy';

  @override
  String get profCopied => 'Copied';

  @override
  String get profCancel => 'Cancel';

  @override
  String get profConfirm => 'Confirm';

  @override
  String get profContactIntro => 'Questions or feedback? Reach out:';

  @override
  String get profNotSet => 'Not set';

  @override
  String get profNoName => 'Your name';

  @override
  String profBmi(String value) {
    return 'BMI $value';
  }

  @override
  String get achFirst => 'First workout';

  @override
  String get achFirstDesc => 'Log your first workout';

  @override
  String get achTen => '10 workouts';

  @override
  String get achTenDesc => 'Log 10 workouts';

  @override
  String get achReps100 => '100 reps';

  @override
  String get achReps100Desc => 'Reach 100 total reps';

  @override
  String get achReps1000 => '1000 reps';

  @override
  String get achReps1000Desc => 'Reach 1000 total reps';

  @override
  String get achStreak3 => '3-day streak';

  @override
  String get achStreak3Desc => 'Work out 3 days in a row';

  @override
  String get achStreak7 => '7-day streak';

  @override
  String get achStreak7Desc => 'Work out 7 days in a row';

  @override
  String get privDataTitle => 'Your data';

  @override
  String get privDataBody =>
      'Your profile and schedule are stored on this device. Workout logs and a profile backup are sent to this app\'s own server.';

  @override
  String get privCameraTitle => 'Camera';

  @override
  String get privCameraBody =>
      'Pose checking runs on the device. Camera frames are never uploaded or saved.';

  @override
  String get privNotifTitle => 'Notifications';

  @override
  String get privNotifBody =>
      'Reminders are sent through Firebase Cloud Messaging. You can turn them off in Profile at any time.';

  @override
  String get privDeleteTitle => 'Deleting data';

  @override
  String get privDeleteBody =>
      'Use Setting to clear the profile and schedule stored on this device.';

  @override
  String get setClearSchedule => 'Clear workout schedule';

  @override
  String get setClearScheduleDesc =>
      'Removes all scheduled workouts on this device.';

  @override
  String get setClearProfile => 'Clear profile';

  @override
  String get setClearProfileDesc =>
      'Removes the profile stored on this device.';

  @override
  String get setDone => 'Done';

  @override
  String get setAbout => 'About';

  @override
  String get homeBmiUnder => 'You are underweight';

  @override
  String get homeBmiOver => 'You are overweight';

  @override
  String get homeBmiObese => 'You are obese';

  @override
  String get homeBmiNone => 'Add your height and weight';

  @override
  String get poseSwitchCamera => 'Switch camera';

  @override
  String get authGuest => 'Try without an account';

  @override
  String get authNotConfigured =>
      'Sign-in is not set up in this build (missing API URL). You can try as a guest.';

  @override
  String get authInvalidCredentials => 'Wrong email or password';

  @override
  String get authEmailTaken => 'This email is already registered';

  @override
  String get authConfirmEmail =>
      'Check your inbox to confirm your email, then sign in';

  @override
  String get authNetwork => 'Cannot reach the server. Check your connection.';

  @override
  String get authFailed => 'Something went wrong. Please try again.';

  @override
  String get authFillAll => 'Please fill in all fields';

  @override
  String get authInvalidEmail => 'Email is not valid';

  @override
  String get authPasswordShort => 'Password must be at least 8 characters';

  @override
  String get authAcceptTerms => 'Please accept the terms to continue';

  @override
  String authWelcomeName(String name) {
    return 'Welcome, $name';
  }

  @override
  String get setAccount => 'Account';

  @override
  String get setGuestAccount => 'Guest (data stays on this device)';

  @override
  String get setSignOut => 'Sign out';

  @override
  String get setSignOutDesc =>
      'You will need to sign in again to see your data.';

  @override
  String get setLeaveGuest => 'Leave guest mode';

  @override
  String get setLeaveGuestDesc =>
      'Go back to sign up or sign in. Guest data stays on this device for next time; it is not moved to an account.';

  @override
  String get authWelcome => 'Welcome!';

  @override
  String get profAvatarGallery => 'Choose from gallery';

  @override
  String get profAvatarCamera => 'Take a photo';

  @override
  String get profAvatarRemove => 'Remove photo';

  @override
  String get profAvatarFailed => 'Could not get the photo';

  @override
  String get profAvatarChange => 'Change profile photo';

  @override
  String get kitAuthConfirmPassword => 'Confirm password';

  @override
  String get authPasswordMismatch => 'Passwords do not match';

  @override
  String get kitActTimerTitle => 'Rest timer';

  @override
  String get kitActTimerHint => 'Countdown';

  @override
  String get kitActTimerStart => 'Start';

  @override
  String get kitActTimerPause => 'Pause';

  @override
  String get kitActTimerReset => 'Reset';

  @override
  String get kitActTimerDone => 'Time is up';

  @override
  String get kitActWorkoutReminder => 'Time to work out';

  @override
  String get kitActRemind => 'Reminder';

  @override
  String get kitActOn => 'On';

  @override
  String get kitActOff => 'Off';

  @override
  String get kitActOk => 'OK';

  @override
  String get kitActClose => 'Close';

  @override
  String get kitActAll => 'All';

  @override
  String get kitActEdit => 'Edit';

  @override
  String get kitActEditSchedule => 'Edit Schedule';

  @override
  String get kitActNotScheduled => 'Not scheduled';

  @override
  String get kitActNoUpcoming =>
      'No upcoming workouts. Add one in the schedule.';

  @override
  String get kitActNoData => 'No data';

  @override
  String get kitActEditAlarm => 'Edit Alarm';

  @override
  String get kitActDeleteAlarm => 'Delete this sleep schedule?';

  @override
  String get kitActNoAlarm => 'No sleep schedule yet. Tap + to add one.';

  @override
  String get kitActOnce => 'Once';

  @override
  String get kitActEveryDay => 'Every day';

  @override
  String get kitActWakeUp => 'Wake-up time';

  @override
  String get kitActLogSleep => 'Log last night';

  @override
  String get kitActNoSleepData => 'No sleep logged in the last 7 days';

  @override
  String kitActBedtimeBody(String time) {
    return 'Time to sleep. Alarm at $time';
  }

  @override
  String get kitActWakeBody => 'Good morning, time to wake up';

  @override
  String get kitActSleepTips =>
      'Adults need 7-9 hours of sleep. Go to bed at the same time every day, avoid screens and caffeine before bed, and keep your room dark and cool.';

  @override
  String get kitActNoMeals => 'No meals today. Pick a meal below to add food.';

  @override
  String get kitActMealReminder => 'Meal time';

  @override
  String kitActReminderSet(String time) {
    return 'Reminder set for $time';
  }

  @override
  String get kitActReminderOff => 'Reminder turned off';

  @override
  String get profGuestBanner => 'Guest mode';

  @override
  String get profGuestBannerDesc =>
      'Data is stored on this device only. Sign up to sync across devices.';

  @override
  String get profWeightProgress => 'Weight progress';

  @override
  String get profWeightLog => 'Log weight';

  @override
  String get profWeightEmpty => 'No weight entries yet.';

  @override
  String get profWeightPrompt => 'Today\'s weight (kg)';

  @override
  String get profWeeklyGoal => 'Weekly goal';

  @override
  String profWeekProgress(int done, int goal) {
    return 'This week: $done/$goal sessions';
  }

  @override
  String profDaysPerWeek(int n) {
    return '$n sessions/week';
  }

  @override
  String get ppEmpty =>
      'No progress photos yet. Tap the camera button to take your first one.';

  @override
  String ppNextOn(String date) {
    return 'Next photo around $date';
  }

  @override
  String get ppSaveTitle => 'Save progress photo';

  @override
  String get ppAngle => 'Angle';

  @override
  String get ppWeight => 'Weight (kg)';

  @override
  String get ppHeight => 'Height (cm)';

  @override
  String get ppBodyFat => 'Body fat (%) - optional';

  @override
  String get ppSave => 'Save';

  @override
  String get ppCancel => 'Cancel';

  @override
  String get ppSaved => 'Photo saved';

  @override
  String get ppSavedLocal =>
      'Saved on this device. Cloud upload will retry later.';

  @override
  String get ppSaveFailed => 'Could not save the photo';

  @override
  String get ppCameraFailed => 'Could not open the camera';

  @override
  String get ppDelete => 'Delete photo';

  @override
  String get ppDeleteConfirm => 'Delete this photo permanently?';

  @override
  String get ppDeleted => 'Photo deleted';

  @override
  String get ppDeleteFailed => 'Could not delete the photo';

  @override
  String get ppGuestNote => 'Guest mode: photos are kept on this device only.';

  @override
  String get ppNeedTwo => 'Take at least 2 photos to compare.';

  @override
  String get ppPickFirst => 'First photo';

  @override
  String get ppPickSecond => 'Second photo';

  @override
  String get ppSelectPhoto => 'Select photo';

  @override
  String get ppPickBoth => 'Select two different photos first.';

  @override
  String get ppMetrics => 'Body metrics';

  @override
  String get ppNoData => 'No data';

  @override
  String get ppBmi => 'BMI';

  @override
  String get ppInvalidWeight => 'Enter a weight between 20 and 400 kg';

  @override
  String get ppInvalidHeight => 'Enter a height between 50 and 250 cm';

  @override
  String get ppInvalidBodyFat => 'Body fat must be between 1 and 70 %';

  @override
  String get ppDifference => 'Difference';

  @override
  String get ppPhotoDetail => 'Photo detail';

  @override
  String get ppSyncing => 'Syncing photos...';

  @override
  String get ppDate => 'Date taken';

  @override
  String get authResetTitle => 'Set a new password';

  @override
  String get authResetHint =>
      'Your account was moved. Enter a new password to continue.';

  @override
  String get authResetNew => 'New password';

  @override
  String get authResetConfirm => 'Confirm new password';

  @override
  String get authResetMismatch =>
      'Passwords must match and contain at least 8 characters.';

  @override
  String get authResetSave => 'Save password';

  @override
  String get authResetCancel => 'Cancel';
}
