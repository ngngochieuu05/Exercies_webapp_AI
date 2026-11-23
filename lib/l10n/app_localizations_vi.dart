// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'FitApp';

  @override
  String get tabExercises => 'Bài tập';

  @override
  String get tabSchedule => 'Lịch tập';

  @override
  String get tabCoach => 'AI Coach';

  @override
  String get tabStats => 'Thống kê';

  @override
  String get retry => 'Thử lại';

  @override
  String get exercisesTitle => 'Luyện Tập Mỗi Ngày';

  @override
  String get exercisesSubtitle =>
      'Khám phá bài tập và cải thiện thể lực của bạn';

  @override
  String get searchHint => 'Tìm kiếm bài tập, nhóm cơ, thiết bị...';

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterCardio => 'Cardio';

  @override
  String get filterChest => 'Ngực';

  @override
  String get filterBack => 'Cơ Lưng';

  @override
  String get filterWaist => 'Bụng';

  @override
  String get filterUpperArms => 'Bắp Tay';

  @override
  String get filterUpperLegs => 'Đùi / Chân';

  @override
  String loadError(String error) {
    return 'Lỗi tải dữ liệu: $error';
  }

  @override
  String get noExercisesFound => 'Không tìm thấy bài tập nào phù hợp.';

  @override
  String muscleGroupLabel(String value) {
    return 'Nhóm cơ: $value';
  }

  @override
  String targetLabel(String value) {
    return 'Mục tiêu: $value';
  }

  @override
  String equipmentLabel(String value) {
    return 'Dụng cụ: $value';
  }

  @override
  String secondaryMusclesLabel(String value) {
    return 'Cơ phụ: $value';
  }

  @override
  String get howToTitle => 'Hướng dẫn thực hiện:';

  @override
  String get noInstructions => 'Chưa có hướng dẫn cho bài tập này.';

  @override
  String get viewDetails => 'Xem chi tiết';

  @override
  String get stepByStep => 'Hướng dẫn từng bước';

  @override
  String get tips => 'Mẹo';

  @override
  String get addToSchedule => 'Thêm vào lịch tập';

  @override
  String get scheduleAdded => 'Đã thêm vào lịch tập.';

  @override
  String get checkFormWithCamera => 'Kiểm tra động tác bằng camera';

  @override
  String get poseNotSupported => 'Chưa hỗ trợ kiểm tra';

  @override
  String get categoryWaist => 'Cơ bụng / Vòng eo';

  @override
  String get categoryUpperArms => 'Bắp tay (Trước/Sau)';

  @override
  String get categoryLowerArms => 'Cẳng tay';

  @override
  String get categoryUpperLegs => 'Đùi / Chân trên';

  @override
  String get categoryLowerLegs => 'Bắp chân / Chân dưới';

  @override
  String get categoryBack => 'Cơ lưng';

  @override
  String get categoryChest => 'Cơ ngực';

  @override
  String get categoryShoulders => 'Cơ vai';

  @override
  String get categoryCardio => 'Cardio / Tim mạch';

  @override
  String get categoryNeck => 'Cơ cổ';

  @override
  String get equipmentBodyWeight => 'Trọng lượng cơ thể';

  @override
  String get equipmentDumbbell => 'Tạ đơn (Dumbbell)';

  @override
  String get equipmentBarbell => 'Tạ đòn (Barbell)';

  @override
  String get equipmentCable => 'Máy kéo cáp';

  @override
  String get equipmentLeverageMachine => 'Máy đòn bẩy';

  @override
  String get equipmentBand => 'Dây kháng lực';

  @override
  String get equipmentSmithMachine => 'Máy Smith';

  @override
  String get equipmentKettlebell => 'Tạ ấm (Kettlebell)';

  @override
  String get equipmentWeighted => 'Tạ thêm';

  @override
  String get equipmentStabilityBall => 'Bóng tập yoga';

  @override
  String get equipmentEzBarbell => 'Thanh tạ EZ';

  @override
  String get scheduleTitle => 'Lịch Tập';

  @override
  String get scheduleSubtitle => 'Lên lịch và theo dõi buổi tập của bạn';

  @override
  String get scheduleEmpty => 'Chưa có buổi tập nào trong ngày này.';

  @override
  String get addScheduleTitle => 'Thêm lịch tập';

  @override
  String get markDone => 'Đánh dấu hoàn thành';

  @override
  String get unmarkDone => 'Bỏ hoàn thành';

  @override
  String get delete => 'Xóa';

  @override
  String setsReps(int sets, int reps) {
    return '$sets hiệp x $reps lần';
  }

  @override
  String get fieldExercise => 'Bài tập';

  @override
  String get pickExercise => 'Chọn bài tập';

  @override
  String get fieldDate => 'Ngày';

  @override
  String get fieldTime => 'Giờ';

  @override
  String get fieldSets => 'Số hiệp';

  @override
  String get fieldReps => 'Số lần';

  @override
  String decreaseField(String label) {
    return 'Giảm $label';
  }

  @override
  String increaseField(String label) {
    return 'Tăng $label';
  }

  @override
  String get saveSchedule => 'Lưu lịch';

  @override
  String get loadExercisesFailed => 'Không tải được danh sách bài tập.';

  @override
  String get weekdayMon => 'T2';

  @override
  String get weekdayTue => 'T3';

  @override
  String get weekdayWed => 'T4';

  @override
  String get weekdayThu => 'T5';

  @override
  String get weekdayFri => 'T6';

  @override
  String get weekdaySat => 'T7';

  @override
  String get weekdaySun => 'CN';

  @override
  String get statsTitle => 'Thể trạng & Thống kê';

  @override
  String get days7 => '7 ngày';

  @override
  String get days30 => '30 ngày';

  @override
  String get statSessions => 'Buổi tập';

  @override
  String get statReps => 'Rep';

  @override
  String get statMinutes => 'Phút';

  @override
  String get repsPerDay => 'Số rep theo ngày';

  @override
  String get noSessionsInRange => 'Chưa có buổi tập nào trong khoảng này';

  @override
  String get recentActivity => 'Hoạt động gần đây';

  @override
  String get noActivity =>
      'Chưa có hoạt động. Hoàn thành một bài tập để xem tại đây.';

  @override
  String exerciseFallback(String id) {
    return 'Bài tập $id';
  }

  @override
  String activitySummary(int reps, int sets) {
    return '$reps rep x $sets set';
  }

  @override
  String activitySummaryMinutes(int reps, int sets, int minutes) {
    return '$reps rep x $sets set - $minutes phút';
  }

  @override
  String loadWorkoutsError(String error) {
    return 'Không thể tải dữ liệu tập luyện: $error';
  }

  @override
  String get coachSuggestions => 'Gợi ý từ huấn luyện viên';

  @override
  String actionEvent(String name) {
    return 'Hành động: $name';
  }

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
  String get coachTitle => 'Trợ lý AI Coach';

  @override
  String get coachGreeting =>
      'Chào bạn! Tôi là trợ lý AI Coach. Hãy hỏi tôi về các bài tập hoặc nói \'đề xuất bài tập\' nhé!';

  @override
  String coachConnError(String error) {
    return 'Xin lỗi, đã xảy ra lỗi kết nối: $error';
  }

  @override
  String get coachRecorded => 'AI Coach ghi nhận hoàn thành bài tập!';

  @override
  String coachSaveFailed(String error) {
    return 'Không thể lưu buổi tập: $error';
  }

  @override
  String get messageHint => 'Nhập tin nhắn...';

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
}
