// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'FitAPP';

  @override
  String get retry => 'Thử lại';

  @override
  String get tips => 'Mẹo';

  @override
  String get themeTooltip => 'Giao diện';

  @override
  String get themeSystem => 'Theo hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get languageTooltip => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo hệ thống';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get send => 'Gửi';

  @override
  String poseError(String error) {
    return 'Lỗi: $error';
  }

  @override
  String poseHud(int reps, int bad, int sets, String angle) {
    return 'Rep: $reps (sai form: $bad)   Set: $sets   Góc: $angle°';
  }

  @override
  String get endSet => 'Hết set';

  @override
  String get submitResult => 'Gửi kết quả';

  @override
  String get submitted => 'Đã gửi kết quả';

  @override
  String submitFailed(String error) {
    return 'Gửi thất bại: $error';
  }

  @override
  String get poseCameraFront => 'Đặt camera đối diện chính diện bạn';

  @override
  String get poseCameraSide => 'Đặt camera ở bên hông bạn (góc nghiêng)';

  @override
  String get kitWorkAddSchedule => 'Thêm lịch tập';

  @override
  String get kitWorkTime => 'Giờ';

  @override
  String get kitWorkDetails => 'Chi tiết buổi tập';

  @override
  String get kitWorkChooseWorkout => 'Chọn bài tập';

  @override
  String get kitWorkUpperbody => 'Thân trên';

  @override
  String get kitWorkDifficulty => 'Độ khó';

  @override
  String get kitWorkBeginner => 'Người mới';

  @override
  String get kitWorkCustomReps => 'Tùy chỉnh số lần lặp';

  @override
  String get kitWorkCustomWeights => 'Tùy chỉnh mức tạ';

  @override
  String get kitWorkSave => 'Lưu';

  @override
  String get kitWorkStep1Title => 'Dang rộng hai tay';

  @override
  String get kitWorkStep1Detail =>
      'Để động tác thoải mái hơn, hãy duỗi thẳng tay khi bắt đầu. Không gập cổ tay.';

  @override
  String get kitWorkStep2Title => 'Đứng trên mũi chân';

  @override
  String get kitWorkStep2Detail =>
      'Nền tảng của động tác là bật nhảy. Lưu ý bạn cần tiếp đất bằng mũi bàn chân.';

  @override
  String get kitWorkStep3Title => 'Điều chỉnh bước chân';

  @override
  String get kitWorkStep3Detail =>
      'Jumping Jack không chỉ là một cú nhảy thông thường. Bạn cũng cần chú ý kỹ đến chuyển động của chân.';

  @override
  String get kitWorkStep4Title => 'Vỗ hai tay';

  @override
  String get kitWorkStep4Detail =>
      'Đừng xem nhẹ bước này. Tiếng vỗ tay giúp bạn giữ nhịp lúc nào không hay khi tập Jumping Jack.';

  @override
  String get kitWorkEasyCalories => 'Dễ | Đốt 390 kcal';

  @override
  String get kitWorkDescriptions => 'Mô tả';

  @override
  String get kitWorkJumpingJackDesc =>
      'Jumping Jack (còn gọi là nhảy chữ X hay nhảy sao) là bài tập nhảy trong đó bạn bật lên và dạng rộng hai chân, đồng thời giơ hai tay qua đầu. Đây là bài tập toàn thân đơn giản, giúp làm nóng cơ thể và tăng nhịp tim.';

  @override
  String get kitWorkReadMore => ' Xem thêm ...';

  @override
  String get kitWorkReadLess => ' Thu gọn';

  @override
  String get kitWorkHowTo => 'Cách thực hiện';

  @override
  String kitWorkSetsCount(int n) {
    return '$n hiệp';
  }

  @override
  String kitWorkCaloriesBurn(int n) {
    return 'Đốt $n kcal';
  }

  @override
  String get kitWorkTimes => 'lần';

  @override
  String get kitWorkFullbody => 'Tập toàn thân';

  @override
  String get kitWorkUpperbodyWorkout => 'Tập thân trên';

  @override
  String get kitWorkLowerbodyWorkout => 'Tập thân dưới';

  @override
  String get kitWorkAbWorkout => 'Tập cơ bụng';

  @override
  String get kitWorkTodayTime => 'Hôm nay, 03:00 chiều';

  @override
  String get kitWorkJuneTime => '05 tháng 6, 02:00 chiều';

  @override
  String get kitWorkBarbell => 'Tạ đòn';

  @override
  String get kitWorkSkippingRope => 'Dây nhảy';

  @override
  String get kitWorkBottle => 'Chai nước 1 lít';

  @override
  String kitWorkSetN(int n) {
    return 'Hiệp $n';
  }

  @override
  String get kitWorkWarmUp => 'Khởi động';

  @override
  String get kitWorkJumpingJack => 'Nhảy Jumping Jack';

  @override
  String get kitWorkSkipping => 'Nhảy dây';

  @override
  String get kitWorkSquats => 'Squat';

  @override
  String get kitWorkArmRaises => 'Nâng tay';

  @override
  String get kitWorkRestDrink => 'Nghỉ và uống nước';

  @override
  String get kitWorkScheduleWorkout => 'Lên lịch tập';

  @override
  String get kitWorkYoullNeed => 'Dụng cụ cần chuẩn bị';

  @override
  String kitWorkItemsCount(int n) {
    return '$n món';
  }

  @override
  String get kitWorkExercises => 'Bài tập';

  @override
  String get kitWorkStartWorkout => 'Bắt đầu tập';

  @override
  String kitWorkExercisesCount(int n) {
    return '$n bài tập';
  }

  @override
  String kitWorkMinsShort(int n) {
    return '$n phút';
  }

  @override
  String get kitWorkTrackerTitle => 'Theo dõi tập luyện';

  @override
  String kitWorkMinsAgo(int n) {
    return '$n phút trước';
  }

  @override
  String get kitWorkDailySchedule => 'Lịch tập hằng ngày';

  @override
  String get kitWorkCheck => 'Xem';

  @override
  String get kitWorkUpcoming => 'Buổi tập sắp tới';

  @override
  String get kitWorkSeeMore => 'Xem thêm';

  @override
  String get kitWorkWhatTrain => 'Bạn muốn tập gì';

  @override
  String get kitWorkDaySun => 'CN';

  @override
  String get kitWorkDayMon => 'T2';

  @override
  String get kitWorkDayTue => 'T3';

  @override
  String get kitWorkDayWed => 'T4';

  @override
  String get kitWorkDayThu => 'T5';

  @override
  String get kitWorkDayFri => 'T6';

  @override
  String get kitWorkDaySat => 'T7';

  @override
  String get kitWorkScheduleTitle => 'Lịch tập luyện';

  @override
  String get kitWorkMarkDone => 'Đánh dấu hoàn thành';

  @override
  String get kitActTitle => 'Theo dõi hoạt động';

  @override
  String get kitActTodayTarget => 'Mục tiêu hôm nay';

  @override
  String get kitActWater => 'Lượng nước uống';

  @override
  String get kitActSteps => 'Số bước chân';

  @override
  String get kitActProgress => 'Tiến độ hoạt động';

  @override
  String get kitActWeekly => 'Hằng tuần';

  @override
  String get kitActMonthly => 'Hằng tháng';

  @override
  String get kitActLatestWorkout => 'Hoạt động gần đây';

  @override
  String get kitActSeeMore => 'Xem thêm';

  @override
  String get kitActDrinkWater => 'Uống 300ml nước';

  @override
  String get kitActSnack => 'Ăn nhẹ (Fitbar)';

  @override
  String get kitActMinAgo => 'Khoảng 1 phút trước';

  @override
  String get kitActHoursAgo => 'Khoảng 3 giờ trước';

  @override
  String get kitActDaySun => 'CN';

  @override
  String get kitActDayMon => 'T2';

  @override
  String get kitActDayTue => 'T3';

  @override
  String get kitActDayWed => 'T4';

  @override
  String get kitActDayThu => 'T5';

  @override
  String get kitActDayFri => 'T6';

  @override
  String get kitActDaySat => 'T7';

  @override
  String get kitActLongMon => 'Thứ Hai';

  @override
  String get kitActLongTue => 'Thứ Ba';

  @override
  String get kitActLongWed => 'Thứ Tư';

  @override
  String get kitActLongThu => 'Thứ Năm';

  @override
  String get kitActLongFri => 'Thứ Sáu';

  @override
  String get kitActLongSat => 'Thứ Bảy';

  @override
  String get kitActLongSun => 'Chủ Nhật';

  @override
  String get kitNotifTitle => 'Thông báo';

  @override
  String get kitNotif1 => 'Đến giờ ăn trưa rồi';

  @override
  String get kitNotif1Time => 'Khoảng 1 phút trước';

  @override
  String get kitNotif2 => 'Đừng bỏ lỡ buổi tập thân dưới nhé';

  @override
  String get kitNotif3 => 'Hãy thêm vài bữa ăn vào kế hoạch nhé';

  @override
  String get kitNotifHoursAgo => 'Khoảng 3 giờ trước';

  @override
  String get kitNotif4 => 'Chúc mừng, bạn đã hoàn thành bài tập A..';

  @override
  String get kitNotif4Time => '29 tháng 5';

  @override
  String get kitNotif6 => 'Ôi, bạn đã bỏ lỡ buổi tập thân dưới...';

  @override
  String get kitNotifApr8 => '8 tháng 4';

  @override
  String get kitFinishedTitle => 'Chúc mừng, bạn đã hoàn thành buổi tập';

  @override
  String get kitFinishedQuote =>
      'Tập luyện là vua, dinh dưỡng là hoàng hậu. Kết hợp cả hai, bạn sẽ có một vương quốc';

  @override
  String get kitFinishedBack => 'Về trang chủ';

  @override
  String get kitTabHome => 'Trang chủ';

  @override
  String get kitTabActivity => 'Hoạt động';

  @override
  String get kitTabPhoto => 'Ảnh';

  @override
  String get kitTabProfile => 'Hồ sơ';

  @override
  String get kitTabWorkoutTracker => 'Theo dõi tập luyện';

  @override
  String get kitTabMealPlanner => 'Kế hoạch bữa ăn';

  @override
  String get kitTabSleepTracker => 'Theo dõi giấc ngủ';

  @override
  String get kitOnbTitle1 => 'Theo dõi mục tiêu';

  @override
  String get kitOnbSub1 =>
      'Đừng lo nếu bạn chưa xác định được mục tiêu, chúng tôi sẽ giúp bạn đặt mục tiêu và theo dõi chúng';

  @override
  String get kitOnbTitle2 => 'Đốt cháy năng lượng';

  @override
  String get kitOnbSub2 =>
      'Hãy tiếp tục cố gắng để đạt mục tiêu. Mệt chỉ là tạm thời, bỏ cuộc bây giờ bạn sẽ tiếc nuối mãi';

  @override
  String get kitOnbTitle3 => 'Ăn uống lành mạnh';

  @override
  String get kitOnbSub3 =>
      'Cùng bắt đầu lối sống lành mạnh, chúng tôi giúp bạn lên thực đơn mỗi ngày. Ăn uống lành mạnh thật vui';

  @override
  String get kitOnbTitle4 => 'Cải thiện\nchất lượng giấc ngủ';

  @override
  String get kitOnbSub4 =>
      'Cải thiện giấc ngủ cùng chúng tôi, ngủ ngon sẽ mang lại tinh thần tốt vào buổi sáng';

  @override
  String get kitOnbFitness => 'Thể hình';

  @override
  String get kitOnbTagline => 'Ai cũng có thể tập luyện';

  @override
  String get kitOnbGetStarted => 'Bắt đầu';

  @override
  String get kitCommonSelect => 'Chọn';

  @override
  String get kitCommonView => 'Xem';

  @override
  String get kitCommonViewMore => 'Xem thêm';

  @override
  String get kitCommonToday => 'Hôm nay';

  @override
  String get kitCommonTomorrow => 'Ngày mai';

  @override
  String get kitCommonYesterday => 'Hôm qua';

  @override
  String get kitAuthHey => 'Xin chào,';

  @override
  String get kitAuthWelcomeBack => 'Chào mừng trở lại';

  @override
  String get kitAuthEmail => 'Email';

  @override
  String get kitAuthPassword => 'Mật khẩu';

  @override
  String get kitAuthForgot => 'Quên mật khẩu?';

  @override
  String get kitAuthLogin => 'Đăng nhập';

  @override
  String get kitAuthOr => '  Hoặc  ';

  @override
  String get kitAuthNoAccount => 'Chưa có tài khoản? ';

  @override
  String get kitAuthRegister => 'Đăng ký';

  @override
  String get kitAuthCreate => 'Tạo tài khoản';

  @override
  String get kitAuthFirstName => 'Tên';

  @override
  String get kitAuthLastName => 'Họ';

  @override
  String get kitAuthTerms =>
      'Tiếp tục nghĩa là bạn đồng ý với Chính sách bảo mật\nvà Điều khoản sử dụng';

  @override
  String get kitAuthHaveAccount => 'Đã có tài khoản? ';

  @override
  String get kitAuthCompleteTitle => 'Hoàn thiện hồ sơ của bạn';

  @override
  String get kitAuthCompleteSub => 'Điều này giúp chúng tôi hiểu bạn hơn!';

  @override
  String get kitAuthMale => 'Nam';

  @override
  String get kitAuthFemale => 'Nữ';

  @override
  String get kitAuthChooseGender => 'Chọn giới tính';

  @override
  String get kitAuthDob => 'Ngày sinh';

  @override
  String get kitAuthWeight => 'Cân nặng';

  @override
  String get kitAuthHeight => 'Chiều cao';

  @override
  String get kitAuthKg => 'KG';

  @override
  String get kitAuthCm => 'CM';

  @override
  String get kitAuthNext => 'Tiếp >';

  @override
  String get kitAuthWelcomeName => 'Chào mừng, Stefani';

  @override
  String get kitAuthAllSet =>
      'Mọi thứ đã sẵn sàng, cùng chinh phục\nmục tiêu của bạn nhé';

  @override
  String get kitAuthGoHome => 'Vào trang chủ';

  @override
  String get kitAuthGoal1 => 'Cải thiện vóc dáng';

  @override
  String get kitAuthGoal1Sub =>
      'Tôi ít mỡ cơ thể\nvà cần / muốn tăng\nthêm cơ bắp';

  @override
  String get kitAuthGoal2 => 'Thon gọn & săn chắc';

  @override
  String get kitAuthGoal2Sub =>
      'Tôi gầy nhưng nhiều mỡ, trông thon\nnhưng không có dáng. Tôi muốn\ntăng cơ nạc đúng cách';

  @override
  String get kitAuthGoal3 => 'Giảm mỡ';

  @override
  String get kitAuthGoal3Sub =>
      'Tôi cần giảm hơn 9 kg. Tôi muốn\ngiảm hết mỡ thừa và tăng\nkhối lượng cơ';

  @override
  String get kitAuthGoalQ => 'Mục tiêu của bạn là gì?';

  @override
  String get kitAuthGoalHelp =>
      'Điều này giúp chúng tôi chọn\nchương trình phù hợp nhất cho bạn';

  @override
  String get kitAuthConfirm => 'Xác nhận';

  @override
  String kitCommonStep(String no) {
    return 'Bước $no';
  }

  @override
  String get kitMealPlannerTitle => 'Kế hoạch bữa ăn';

  @override
  String get kitMealNutritions => 'Dinh dưỡng bữa ăn';

  @override
  String get kitMealWeekly => 'Hằng tuần';

  @override
  String get kitMealMonthly => 'Hằng tháng';

  @override
  String kitMealMinsAgo(int n) {
    return '$n phút trước';
  }

  @override
  String get kitMealDailySchedule => 'Lịch bữa ăn hằng ngày';

  @override
  String get kitMealCheck => 'Xem';

  @override
  String get kitMealTodayMeals => 'Bữa ăn hôm nay';

  @override
  String get kitMealBreakfast => 'Bữa sáng';

  @override
  String get kitMealLunch => 'Bữa trưa';

  @override
  String get kitMealDinner => 'Bữa tối';

  @override
  String get kitMealSnack => 'Bữa phụ';

  @override
  String get kitMealSnacks => 'Bữa phụ';

  @override
  String get kitMealDessert => 'Tráng miệng';

  @override
  String kitMealFoodsCount(int n) {
    return '$n+ món ăn';
  }

  @override
  String get kitMealFindSomething => 'Tìm món để ăn';

  @override
  String get kitMealSun => 'CN';

  @override
  String get kitSleepSun => 'CN';

  @override
  String get kitMealMon => 'T2';

  @override
  String get kitSleepMon => 'T2';

  @override
  String get kitMealTue => 'T3';

  @override
  String get kitSleepTue => 'T3';

  @override
  String get kitMealWed => 'T4';

  @override
  String get kitSleepWed => 'T4';

  @override
  String get kitMealThu => 'T5';

  @override
  String get kitSleepThu => 'T5';

  @override
  String get kitMealFri => 'T6';

  @override
  String get kitSleepFri => 'T6';

  @override
  String get kitMealSat => 'T7';

  @override
  String get kitSleepSat => 'T7';

  @override
  String get kitMealSearchPancake => 'Tìm bánh pancake';

  @override
  String get kitMealCategory => 'Danh mục';

  @override
  String get kitMealRecommendation => 'Gợi ý\ncho chế độ ăn';

  @override
  String get kitMealPopular => 'Phổ biến';

  @override
  String get kitMealScheduleTitle => 'Lịch bữa ăn';

  @override
  String kitMealItemsCalories(int n, int cal) {
    return '$n món | $cal kcal';
  }

  @override
  String get kitMealTodayNutritions => 'Dinh dưỡng bữa ăn hôm nay';

  @override
  String get kitMealCalories => 'Calo';

  @override
  String get kitMealProteins => 'Protein';

  @override
  String get kitMealFats => 'Chất béo';

  @override
  String get kitMealCarbo => 'Tinh bột';

  @override
  String get kitFoodSalmonNigiri => 'Sushi cá hồi';

  @override
  String get kitFoodLowfatMilk => 'Sữa ít béo';

  @override
  String get kitFoodSalad => 'Salad';

  @override
  String get kitFoodCake => 'Bánh ngọt';

  @override
  String get kitFoodPie => 'Bánh nướng';

  @override
  String get kitFoodSmoothies => 'Sinh tố';

  @override
  String get kitFoodBlueberryPancake => 'Bánh pancake việt quất';

  @override
  String get kitFoodHoneyPancake => 'Bánh pancake mật ong';

  @override
  String get kitFoodCanaiBread => 'Bánh mì canai';

  @override
  String get kitFoodMedium => 'Vừa';

  @override
  String get kitFoodEasy => 'Dễ';

  @override
  String get kitFoodCoffee => 'Cà phê';

  @override
  String get kitFoodChickenSteak => 'Bít tết gà';

  @override
  String get kitFoodMilk => 'Sữa';

  @override
  String get kitFoodOrange => 'Cam';

  @override
  String get kitFoodApplePie => 'Bánh táo';

  @override
  String get kitFoodOatmeal => 'Yến mạch';

  @override
  String get kitFoodWheatFlour => 'Bột mì';

  @override
  String get kitFoodSugar => 'Đường';

  @override
  String get kitFoodBakingSoda => 'Muối nở';

  @override
  String get kitFoodEggs => 'Trứng';

  @override
  String get kitFoodNutrition => 'Dinh dưỡng';

  @override
  String get kitFoodDescriptions => 'Mô tả';

  @override
  String get kitFoodReadMore => 'Xem thêm ...';

  @override
  String get kitFoodReadLess => 'Thu gọn';

  @override
  String get kitFoodIngredientsTitle => 'Nguyên liệu\nbạn cần chuẩn bị';

  @override
  String get kitFoodStepByStep => 'Từng bước thực hiện';

  @override
  String get kitFoodStep1 => 'Chuẩn bị đầy đủ các nguyên liệu cần thiết';

  @override
  String get kitFoodStep2 => 'Trộn bột mì, đường, muối và bột nở';

  @override
  String get kitFoodStep3 =>
      'Trong một tô khác, trộn trứng với sữa tươi cho đến khi hòa quyện';

  @override
  String get kitFoodStep4 =>
      'Đổ hỗn hợp trứng sữa vào hỗn hợp khô, khuấy đến khi mịn';

  @override
  String get kitFoodDescription =>
      'Pancake là món sáng được nhiều người yêu thích, ai mà không thích chứ? Nhất là khi rưới thêm mật ong thật lên trên, ai cũng mê! Ngoài hương vị thơm ngon, món này còn làm nhanh và dễ biến tấu với các loại topping bạn thích.';

  @override
  String kitFoodMins(int n) {
    return '$n phút';
  }

  @override
  String kitFoodFats(int n) {
    return '${n}g chất béo';
  }

  @override
  String kitFoodProteins(int n) {
    return '${n}g protein';
  }

  @override
  String kitFoodCarbo(int n) {
    return '${n}g tinh bột';
  }

  @override
  String kitFoodGrams(int n) {
    return '$n g';
  }

  @override
  String kitFoodTbsp(int n) {
    return '$n muỗng canh';
  }

  @override
  String kitFoodTsp(int n) {
    return '$n muỗng cà phê';
  }

  @override
  String kitFoodEggCount(int n) {
    return '$n quả';
  }

  @override
  String kitFoodItemsHeader(int n) {
    return '$n nguyên liệu';
  }

  @override
  String kitFoodStepsHeader(int n) {
    return '$n bước';
  }

  @override
  String kitFoodBy(String name) {
    return 'bởi $name';
  }

  @override
  String kitFoodAddToMeal(String meal) {
    return 'Thêm vào $meal';
  }

  @override
  String get kitSleepTrackerTitle => 'Theo dõi giấc ngủ';

  @override
  String kitSleepHours(int n) {
    return '$n giờ';
  }

  @override
  String get kitSleepLastNight => 'Giấc ngủ đêm qua';

  @override
  String get kitSleepLastNightValue => '8 giờ 20 phút';

  @override
  String get kitSleepDaily => 'Lịch ngủ hằng ngày';

  @override
  String get kitSleepCheck => 'Xem';

  @override
  String get kitSleepTodaySchedule => 'Lịch hôm nay';

  @override
  String get kitSleepBedtime => 'Giờ đi ngủ';

  @override
  String get kitSleepAlarm => 'Báo thức';

  @override
  String kitSleepInDuration(int h, int m) {
    return 'sau $h giờ $m phút';
  }

  @override
  String kitSleepHm(int h, int m) {
    return '$h giờ $m phút';
  }

  @override
  String get kitSleepScheduleTitle => 'Lịch ngủ';

  @override
  String get kitSleepIdeal => 'Thời gian ngủ lý tưởng';

  @override
  String get kitSleepLearnMore => 'Tìm hiểu thêm';

  @override
  String get kitSleepYourSchedule => 'Lịch của bạn';

  @override
  String kitSleepTonight(int h, int m) {
    return 'Đêm nay bạn sẽ ngủ\n$h giờ $m phút';
  }

  @override
  String get kitSleepAddAlarm => 'Thêm báo thức';

  @override
  String get kitSleepHoursOfSleep => 'Số giờ ngủ';

  @override
  String get kitSleepRepeat => 'Lặp lại';

  @override
  String get kitSleepMonToFri => 'T2 đến T6';

  @override
  String get kitSleepVibrate => 'Rung khi báo thức kêu';

  @override
  String get kitSleepAdd => 'Thêm';

  @override
  String get kitPhotoTitle => 'Ảnh tiến trình';

  @override
  String get kitPhotoReminder => 'Nhắc nhở!';

  @override
  String get kitPhotoNext => 'Lần chụp ảnh tiếp theo vào ngày 08 tháng 7';

  @override
  String get kitPhotoTrack => 'Theo dõi tiến trình\nmỗi tháng bằng ảnh';

  @override
  String get kitPhotoLearnMore => 'Tìm hiểu thêm';

  @override
  String get kitPhotoCompareMy => 'So sánh ảnh của tôi';

  @override
  String get kitPhotoCompare => 'So sánh';

  @override
  String get kitPhotoGallery => 'Thư viện ảnh';

  @override
  String get kitPhotoSeeMore => 'Xem thêm';

  @override
  String get kitPhotoDate1 => '2 tháng 6';

  @override
  String get kitPhotoDate2 => '5 tháng 5';

  @override
  String get kitPhotoComparison => 'So sánh';

  @override
  String get kitPhotoSelectMonth1 => 'Chọn tháng 1';

  @override
  String get kitPhotoSelectMonth2 => 'Chọn tháng 2';

  @override
  String get kitPhotoSelectMonth => 'Chọn tháng';

  @override
  String get kitPhotoResult => 'Kết quả';

  @override
  String get kitPhotoPhoto => 'Ảnh';

  @override
  String get kitPhotoStatistic => 'Thống kê';

  @override
  String get kitPhotoAvgProgress => 'Tiến trình trung bình';

  @override
  String get kitPhotoGood => 'Tốt';

  @override
  String get kitPhotoFront => 'Mặt trước';

  @override
  String get kitPhotoBack => 'Mặt sau';

  @override
  String get kitPhotoLeft => 'Bên trái';

  @override
  String get kitPhotoRight => 'Bên phải';

  @override
  String get kitPhotoLoseWeight => 'Giảm cân';

  @override
  String get kitPhotoHeight => 'Tăng chiều cao';

  @override
  String get kitPhotoMuscle => 'Tăng khối lượng cơ';

  @override
  String get kitPhotoAbs => 'Cơ bụng';

  @override
  String get kitPhotoBackHome => 'Về trang chủ';

  @override
  String kitPhotoMinsAgo(int n) {
    return '$n phút trước';
  }

  @override
  String get kitPhotoMonth1 => 'Tháng 1';

  @override
  String get kitPhotoMs1 => 'Th1';

  @override
  String get kitPhotoMonth2 => 'Tháng 2';

  @override
  String get kitPhotoMs2 => 'Th2';

  @override
  String get kitPhotoMonth3 => 'Tháng 3';

  @override
  String get kitPhotoMs3 => 'Th3';

  @override
  String get kitPhotoMonth4 => 'Tháng 4';

  @override
  String get kitPhotoMs4 => 'Th4';

  @override
  String get kitPhotoMonth5 => 'Tháng 5';

  @override
  String get kitPhotoMs5 => 'Th5';

  @override
  String get kitPhotoMonth6 => 'Tháng 6';

  @override
  String get kitPhotoMs6 => 'Th6';

  @override
  String get kitPhotoMonth7 => 'Tháng 7';

  @override
  String get kitPhotoMs7 => 'Th7';

  @override
  String get kitPhotoMonth8 => 'Tháng 8';

  @override
  String get kitPhotoMonth9 => 'Tháng 9';

  @override
  String get kitPhotoMonth10 => 'Tháng 10';

  @override
  String get kitPhotoMonth11 => 'Tháng 11';

  @override
  String get kitPhotoMonth12 => 'Tháng 12';

  @override
  String get kitHomeWelcomeBack => 'Chào mừng trở lại,';

  @override
  String get kitHomeBmi => 'BMI (Chỉ số khối cơ thể)';

  @override
  String get kitHomeNormalWeight => 'Cân nặng của bạn bình thường';

  @override
  String get kitHomeTodayTarget => 'Mục tiêu hôm nay';

  @override
  String get kitHomeCheck => 'Kiểm tra';

  @override
  String get kitHomeActivityStatus => 'Trạng thái hoạt động';

  @override
  String get kitHomeHeartRate => 'Nhịp tim';

  @override
  String get kitHomeWaterIntake => 'Lượng nước uống';

  @override
  String get kitHomeWaterTotal => '4 lít';

  @override
  String get kitHomeRealtime => 'Cập nhật theo thời gian thực';

  @override
  String get kitHomeWaterNow => '4pm - nay';

  @override
  String get kitHomeSleep => 'Giấc ngủ';

  @override
  String get kitHomeSleepValue => '8 giờ 20 phút';

  @override
  String get kitHomeCalories => 'Calo';

  @override
  String get kitHomeCalLeft => '230kCal\ncòn lại';

  @override
  String get kitHomeWorkoutProgress => 'Tiến độ tập luyện';

  @override
  String get kitHomeWeekly => 'Hàng tuần';

  @override
  String get kitHomeMonthly => 'Hàng tháng';

  @override
  String get kitHomeLatestWorkout => 'Bài tập gần đây';

  @override
  String get kitHomeSeeMore => 'Xem thêm';

  @override
  String get kitHomeWorkoutFull => 'Tập toàn thân';

  @override
  String get kitHomeWorkoutLower => 'Tập thân dưới';

  @override
  String get kitHomeWorkoutAb => 'Tập cơ bụng';

  @override
  String get kitHomeSun => 'CN';

  @override
  String get kitHomeMon => 'T2';

  @override
  String get kitHomeTue => 'T3';

  @override
  String get kitHomeWed => 'T4';

  @override
  String get kitHomeThu => 'T5';

  @override
  String get kitHomeFri => 'T6';

  @override
  String get kitHomeSat => 'T7';

  @override
  String kitHomeMinsAgo(int n) {
    return '$n phút trước';
  }

  @override
  String kitCommonWorkoutMeta(String kcal, String time) {
    return 'Đốt $kcal calo | $time phút';
  }

  @override
  String get kitProfilePersonal => 'Thông tin cá nhân';

  @override
  String get kitProfileAchievement => 'Thành tích';

  @override
  String get kitProfileActivityHistory => 'Lịch sử hoạt động';

  @override
  String get kitProfileWorkoutProgress => 'Tiến độ tập luyện';

  @override
  String get kitProfileContact => 'Liên hệ';

  @override
  String get kitProfilePrivacy => 'Chính sách bảo mật';

  @override
  String get kitProfileSetting => 'Cài đặt';

  @override
  String get kitProfileProgram => 'Chương trình giảm mỡ';

  @override
  String get kitProfileEdit => 'Sửa';

  @override
  String get kitProfileHeight => 'Chiều cao';

  @override
  String get kitProfileWeight => 'Cân nặng';

  @override
  String get kitProfileAge => 'Tuổi';

  @override
  String get kitProfileAccount => 'Tài khoản';

  @override
  String get kitProfileNotification => 'Thông báo';

  @override
  String get kitProfilePopup => 'Thông báo bật lên';

  @override
  String get kitProfileOther => 'Khác';

  @override
  String get kitProfileLanguage => 'Ngôn ngữ';

  @override
  String get kitProfileLangSystem => 'Hệ thống';

  @override
  String get kitProfileLangVi => 'Tiếng Việt';

  @override
  String get kitProfileLangEn => 'English';

  @override
  String get schedEmptyDay => 'Ngày này chưa có lịch tập';

  @override
  String get schedPickExercise => 'Chọn bài tập';

  @override
  String get schedSearchHint => 'Tìm bài tập';

  @override
  String get schedNoResults => 'Không tìm thấy bài tập';

  @override
  String get schedNotChosen => 'Chưa chọn';

  @override
  String get schedDiffEasy => 'Dễ';

  @override
  String get schedDiffMedium => 'Trung bình';

  @override
  String get schedDiffHard => 'Khó';

  @override
  String get schedSets => 'Số hiệp';

  @override
  String get schedReps => 'Số lần';

  @override
  String schedSetsReps(int sets, int reps) {
    return '$sets hiệp x $reps lần';
  }

  @override
  String get schedPickFirst => 'Hãy chọn bài tập trước';

  @override
  String get schedSaved => 'Đã lưu lịch tập';

  @override
  String get schedMarkUndone => 'Bỏ đánh dấu xong';

  @override
  String get schedDeleteTitle => 'Xóa buổi tập này?';

  @override
  String get schedDelete => 'Xóa';

  @override
  String get schedCancel => 'Hủy';

  @override
  String get schedLoadFailed => 'Không tải được danh sách bài tập';

  @override
  String get actAgoNow => 'Vừa xong';

  @override
  String actAgoMin(int n) {
    return '$n phút trước';
  }

  @override
  String actAgoHour(int n) {
    return '$n giờ trước';
  }

  @override
  String actAgoDay(int n) {
    return '$n ngày trước';
  }

  @override
  String actSetsReps(int sets, int reps) {
    return '$sets hiệp x $reps lần';
  }

  @override
  String get actNoWorkout => 'Chưa có buổi tập';

  @override
  String get actNoNotif => 'Chưa có thông báo';

  @override
  String get actExercise => 'Bài tập';

  @override
  String get actSets => 'Hiệp';

  @override
  String get actReps => 'Lần mỗi hiệp';

  @override
  String get actDuration => 'Thời lượng';

  @override
  String actDurationValue(int m, int s) {
    return '$m phút $s giây';
  }

  @override
  String get actCompletedAt => 'Hoàn thành lúc';

  @override
  String get actCaloriesEst => 'Calo (ước tính)';

  @override
  String actTotalReps(int n) {
    return '$n lần';
  }

  @override
  String get progLoadError => 'Không tải được danh sách bài tập';

  @override
  String get progRetry => 'Thử lại';

  @override
  String get progEmpty => 'Chưa có bài tập';

  @override
  String get progSaved => 'Đã lưu buổi tập';

  @override
  String get progSaveFailed => 'Không lưu được buổi tập. Kiểm tra kết nối.';

  @override
  String get progCheckCamera => 'Kiểm tra động tác bằng camera';

  @override
  String get progSetsLabel => 'Số hiệp';

  @override
  String get progRepsLabel => 'Số lần';

  @override
  String progKcalEstimate(int n) {
    return 'Khoảng $n kcal (ước tính)';
  }

  @override
  String get progNoVideo => 'Chưa có video minh họa';

  @override
  String get progNoSteps => 'Bài này chưa có hướng dẫn từng bước';

  @override
  String progMuscleEquip(String target, String equipment) {
    return '$target | $equipment';
  }

  @override
  String progDetailInfo(int count, int mins) {
    return '$count bài | $mins phút';
  }

  @override
  String get profName => 'Tên hiển thị';

  @override
  String get profGender => 'Giới tính';

  @override
  String get profMale => 'Nam';

  @override
  String get profFemale => 'Nữ';

  @override
  String get profOther => 'Khác';

  @override
  String get profBirthYear => 'Năm sinh';

  @override
  String get profGoal => 'Mục tiêu';

  @override
  String get profGoalLose => 'Giảm mỡ';

  @override
  String get profGoalMuscle => 'Tăng cơ';

  @override
  String get profGoalFit => 'Giữ dáng';

  @override
  String get profErrHeight => 'Chiều cao phải từ 50 đến 250 cm';

  @override
  String get profErrWeight => 'Cân nặng phải từ 20 đến 400 kg';

  @override
  String get profErrYear => 'Năm sinh không hợp lệ';

  @override
  String get profSaved => 'Đã lưu hồ sơ';

  @override
  String get profLoadFailed =>
      'Không tải được dữ liệu. Backend có đang chạy không?';

  @override
  String get profRetry => 'Thử lại';

  @override
  String get profNoHistory => 'Chưa có buổi tập nào';

  @override
  String get profCopy => 'Sao chép';

  @override
  String get profCopied => 'Đã sao chép';

  @override
  String get profCancel => 'Hủy';

  @override
  String get profConfirm => 'Xác nhận';

  @override
  String get profContactIntro => 'Có thắc mắc hoặc góp ý? Liên hệ:';

  @override
  String get profNotSet => 'Chưa đặt';

  @override
  String get profNoName => 'Tên của bạn';

  @override
  String profBmi(String value) {
    return 'BMI $value';
  }

  @override
  String get achFirst => 'Buổi tập đầu tiên';

  @override
  String get achFirstDesc => 'Ghi lại buổi tập đầu tiên';

  @override
  String get achTen => '10 buổi tập';

  @override
  String get achTenDesc => 'Ghi lại 10 buổi tập';

  @override
  String get achReps100 => '100 lần tập';

  @override
  String get achReps100Desc => 'Đạt tổng 100 lần tập';

  @override
  String get achReps1000 => '1000 lần tập';

  @override
  String get achReps1000Desc => 'Đạt tổng 1000 lần tập';

  @override
  String get achStreak3 => 'Chuỗi 3 ngày';

  @override
  String get achStreak3Desc => 'Tập 3 ngày liên tiếp';

  @override
  String get achStreak7 => 'Chuỗi 7 ngày';

  @override
  String get achStreak7Desc => 'Tập 7 ngày liên tiếp';

  @override
  String get privDataTitle => 'Dữ liệu của bạn';

  @override
  String get privDataBody =>
      'Hồ sơ và lịch tập được lưu trên máy. Nhật ký tập và bản sao lưu hồ sơ được gửi lên máy chủ riêng của ứng dụng.';

  @override
  String get privCameraTitle => 'Camera';

  @override
  String get privCameraBody =>
      'Kiểm tra động tác chạy ngay trên máy. Hình từ camera không được tải lên hay lưu lại.';

  @override
  String get privNotifTitle => 'Thông báo';

  @override
  String get privNotifBody =>
      'Nhắc tập được gửi qua Firebase Cloud Messaging. Bạn có thể tắt bất cứ lúc nào trong Hồ sơ.';

  @override
  String get privDeleteTitle => 'Xóa dữ liệu';

  @override
  String get privDeleteBody =>
      'Dùng mục Cài đặt để xóa hồ sơ và lịch tập lưu trên máy.';

  @override
  String get setClearSchedule => 'Xóa lịch tập';

  @override
  String get setClearScheduleDesc => 'Xóa toàn bộ lịch tập trên máy này.';

  @override
  String get setClearProfile => 'Xóa hồ sơ';

  @override
  String get setClearProfileDesc => 'Xóa hồ sơ lưu trên máy này.';

  @override
  String get setDone => 'Đã xong';

  @override
  String get setAbout => 'Giới thiệu';

  @override
  String get homeBmiUnder => 'Bạn đang thiếu cân';

  @override
  String get homeBmiOver => 'Bạn đang thừa cân';

  @override
  String get homeBmiObese => 'Bạn đang béo phì';

  @override
  String get homeBmiNone => 'Nhập chiều cao và cân nặng';

  @override
  String get poseSwitchCamera => 'Đổi camera';

  @override
  String get authGuest => 'Dùng thử không cần tài khoản';

  @override
  String get authNotConfigured =>
      'Bản này chưa cấu hình địa chỉ máy chủ. Bạn có thể dùng thử dạng khách.';

  @override
  String get authInvalidCredentials => 'Sai email hoặc mật khẩu';

  @override
  String get authEmailTaken => 'Email này đã được đăng ký';

  @override
  String get authConfirmEmail =>
      'Hãy mở email để xác nhận tài khoản, sau đó đăng nhập';

  @override
  String get authNetwork => 'Không kết nối được máy chủ. Kiểm tra mạng.';

  @override
  String get authFailed => 'Có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get authFillAll => 'Vui lòng nhập đủ thông tin';

  @override
  String get authInvalidEmail => 'Email không hợp lệ';

  @override
  String get authPasswordShort => 'Mật khẩu cần ít nhất 8 ký tự';

  @override
  String get authAcceptTerms => 'Vui lòng đồng ý điều khoản để tiếp tục';

  @override
  String authWelcomeName(String name) {
    return 'Chào mừng, $name';
  }

  @override
  String get setAccount => 'Tài khoản';

  @override
  String get setGuestAccount => 'Khách (dữ liệu chỉ lưu trên máy)';

  @override
  String get setSignOut => 'Đăng xuất';

  @override
  String get setSignOutDesc =>
      'Bạn sẽ cần đăng nhập lại để xem dữ liệu của mình.';

  @override
  String get setLeaveGuest => 'Thoát chế độ khách';

  @override
  String get setLeaveGuestDesc =>
      'Quay về màn đăng ký/đăng nhập. Dữ liệu khách vẫn giữ trên máy, dùng thử lại sẽ thấy; không tự chuyển sang tài khoản.';

  @override
  String get authWelcome => 'Chào mừng bạn!';

  @override
  String get profAvatarGallery => 'Chọn từ thư viện';

  @override
  String get profAvatarCamera => 'Chụp ảnh';

  @override
  String get profAvatarRemove => 'Xóa ảnh';

  @override
  String get profAvatarFailed => 'Không lấy được ảnh';

  @override
  String get profAvatarChange => 'Đổi ảnh đại diện';

  @override
  String get kitAuthConfirmPassword => 'Xác nhận mật khẩu';

  @override
  String get authPasswordMismatch => 'Mật khẩu xác nhận không khớp';

  @override
  String get kitActTimerTitle => 'Hẹn giờ nghỉ';

  @override
  String get kitActTimerHint => 'Đếm ngược';

  @override
  String get kitActTimerStart => 'Bắt đầu';

  @override
  String get kitActTimerPause => 'Tạm dừng';

  @override
  String get kitActTimerReset => 'Đặt lại';

  @override
  String get kitActTimerDone => 'Hết giờ';

  @override
  String get kitActWorkoutReminder => 'Đến giờ tập';

  @override
  String get kitActRemind => 'Nhắc nhở';

  @override
  String get kitActOn => 'Bật';

  @override
  String get kitActOff => 'Tắt';

  @override
  String get kitActOk => 'OK';

  @override
  String get kitActClose => 'Đóng';

  @override
  String get kitActAll => 'Tất cả';

  @override
  String get kitActEdit => 'Sửa';

  @override
  String get kitActEditSchedule => 'Sửa lịch';

  @override
  String get kitActNotScheduled => 'Chưa có lịch';

  @override
  String get kitActNoUpcoming =>
      'Chưa có buổi tập sắp tới. Hãy thêm trong lịch tập.';

  @override
  String get kitActNoData => 'Chưa có dữ liệu';

  @override
  String get kitActEditAlarm => 'Sửa báo thức';

  @override
  String get kitActDeleteAlarm => 'Xóa lịch ngủ này?';

  @override
  String get kitActNoAlarm => 'Chưa có lịch ngủ. Bấm + để thêm.';

  @override
  String get kitActOnce => 'Một lần';

  @override
  String get kitActEveryDay => 'Hằng ngày';

  @override
  String get kitActWakeUp => 'Giờ thức dậy';

  @override
  String get kitActLogSleep => 'Ghi giấc ngủ đêm qua';

  @override
  String get kitActNoSleepData => 'Chưa ghi giấc ngủ nào trong 7 ngày qua';

  @override
  String kitActBedtimeBody(String time) {
    return 'Đến giờ đi ngủ. Báo thức lúc $time';
  }

  @override
  String get kitActWakeBody => 'Chào buổi sáng, đến giờ dậy rồi';

  @override
  String get kitActSleepTips =>
      'Người trưởng thành cần ngủ 7-9 giờ. Đi ngủ cùng một giờ mỗi ngày, tránh màn hình và cà phê trước khi ngủ, giữ phòng tối và mát.';

  @override
  String get kitActNoMeals =>
      'Hôm nay chưa có món nào. Chọn một bữa bên dưới để thêm món.';

  @override
  String get kitActMealReminder => 'Đến giờ ăn';

  @override
  String kitActReminderSet(String time) {
    return 'Đã đặt nhắc lúc $time';
  }

  @override
  String get kitActReminderOff => 'Đã tắt nhắc';

  @override
  String get profGuestBanner => 'Đang dùng chế độ khách';

  @override
  String get profGuestBannerDesc =>
      'Dữ liệu chỉ lưu trên máy này. Đăng ký tài khoản để đồng bộ giữa các thiết bị.';

  @override
  String get profWeightProgress => 'Tiến trình cân nặng';

  @override
  String get profWeightLog => 'Ghi cân nặng';

  @override
  String get profWeightEmpty => 'Chưa có bản ghi cân nặng nào.';

  @override
  String get profWeightPrompt => 'Cân nặng hôm nay (kg)';

  @override
  String get profWeeklyGoal => 'Mục tiêu mỗi tuần';

  @override
  String profWeekProgress(int done, int goal) {
    return 'Tuần này: $done/$goal buổi';
  }

  @override
  String profDaysPerWeek(int n) {
    return '$n buổi/tuần';
  }

  @override
  String get ppEmpty =>
      'Chưa có ảnh tiến trình. Nhấn nút máy ảnh để chụp tấm đầu tiên.';

  @override
  String ppNextOn(String date) {
    return 'Lần chụp tiếp theo khoảng $date';
  }

  @override
  String get ppSaveTitle => 'Lưu ảnh tiến trình';

  @override
  String get ppAngle => 'Góc chụp';

  @override
  String get ppWeight => 'Cân nặng (kg)';

  @override
  String get ppHeight => 'Chiều cao (cm)';

  @override
  String get ppBodyFat => 'Tỉ lệ mỡ (%) - không bắt buộc';

  @override
  String get ppSave => 'Lưu';

  @override
  String get ppCancel => 'Hủy';

  @override
  String get ppSaved => 'Đã lưu ảnh';

  @override
  String get ppSavedLocal => 'Đã lưu trên máy. Sẽ thử tải lên đám mây lại sau.';

  @override
  String get ppSaveFailed => 'Không lưu được ảnh';

  @override
  String get ppCameraFailed => 'Không mở được máy ảnh';

  @override
  String get ppDelete => 'Xóa ảnh';

  @override
  String get ppDeleteConfirm => 'Xóa vĩnh viễn ảnh này?';

  @override
  String get ppDeleted => 'Đã xóa ảnh';

  @override
  String get ppDeleteFailed => 'Không xóa được ảnh';

  @override
  String get ppGuestNote => 'Chế độ khách: ảnh chỉ lưu trên máy này.';

  @override
  String get ppNeedTwo => 'Cần ít nhất 2 ảnh để so sánh.';

  @override
  String get ppPickFirst => 'Ảnh thứ nhất';

  @override
  String get ppPickSecond => 'Ảnh thứ hai';

  @override
  String get ppSelectPhoto => 'Chọn ảnh';

  @override
  String get ppPickBoth => 'Hãy chọn hai ảnh khác nhau trước.';

  @override
  String get ppMetrics => 'Chỉ số cơ thể';

  @override
  String get ppNoData => 'Chưa có dữ liệu';

  @override
  String get ppBmi => 'BMI';

  @override
  String get ppInvalidWeight => 'Nhập cân nặng từ 20 đến 400 kg';

  @override
  String get ppInvalidHeight => 'Nhập chiều cao từ 50 đến 250 cm';

  @override
  String get ppInvalidBodyFat => 'Tỉ lệ mỡ phải từ 1 đến 70 %';

  @override
  String get ppDifference => 'Chênh lệch';

  @override
  String get ppPhotoDetail => 'Chi tiết ảnh';

  @override
  String get ppSyncing => 'Đang đồng bộ ảnh...';

  @override
  String get ppDate => 'Ngày chụp';

  @override
  String get authResetTitle => 'Đặt mật khẩu mới';

  @override
  String get authResetHint =>
      'Tài khoản của bạn đã được chuyển. Hãy đặt mật khẩu mới để tiếp tục.';

  @override
  String get authResetNew => 'Mật khẩu mới';

  @override
  String get authResetConfirm => 'Nhập lại mật khẩu mới';

  @override
  String get authResetMismatch =>
      'Hai mật khẩu phải khớp và có ít nhất 8 ký tự.';

  @override
  String get authResetSave => 'Lưu mật khẩu';

  @override
  String get authResetCancel => 'Hủy';
}
