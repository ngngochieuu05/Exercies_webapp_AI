import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../core/locale_mode.dart';
import '../../models/api_service.dart';

typedef Triplet = (int, int, int);

Triplet _triplet(List t) => (t[0] as int, t[1] as int, t[2] as int);
List<String> _strs(Object? l) => [for (final s in (l as List?) ?? []) '$s'];

class PoseCheck {
  PoseCheck.fromJson(Map<String, dynamic> j)
    : name = '${j['name']}',
      triplet = _triplet(j['triplet'] as List),
      min = (j['min'] as num?)?.toDouble() ?? 0,
      max = (j['max'] as num?)?.toDouble() ?? 180,
      phase = '${j['phase'] ?? 'any'}',
      messageVi = '${j['message_vi'] ?? j['name']}',
      messageEn = '${j['message_en'] ?? j['message_vi'] ?? j['name']}';
  final String name, phase, messageVi, messageEn;
  String get message => appLang == 'en' ? messageEn : messageVi;
  final Triplet triplet;
  final double min, max;
}

class PoseRule {
  PoseRule.fromJson(Map<String, dynamic> j)
    : exerciseId = '${j['exercise_id']}',
      label = '${j['label'] ?? ''}',
      labelEn = '${j['label_en'] ?? j['label'] ?? ''}',
      view = '${j['view'] ?? 'side'}',
      primaryName = '${(j['primary'] as Map)['name']}',
      triplets = [
        for (final t in (j['primary']['triplets'] as List)) _triplet(t as List),
      ],
      downBelow = (j['primary']['down'] ?? 'below') == 'below',
      downThreshold = (j['primary']['down_threshold'] as num).toDouble(),
      upThreshold = (j['primary']['up_threshold'] as num).toDouble(),
      checks = [
        for (final c in (j['checks'] as List?) ?? [])
          PoseCheck.fromJson(c as Map<String, dynamic>),
      ],
      tipsVi = _strs(j['tips_vi']),
      stepsVi = _strs(j['steps_vi']),
      tipsEn = _strs(j['tips_en']),
      stepsEn = _strs(j['steps_en']),
      verified = j['verified'] == true;

  final String exerciseId, label, labelEn, view, primaryName;
  final List<Triplet> triplets;
  final bool downBelow, verified;
  final double downThreshold, upThreshold;
  final List<PoseCheck> checks;
  final List<String> tipsVi, stepsVi, tipsEn, stepsEn;

  /// Theo ngôn ngữ hiện tại; thiếu bản en thì rơi về vi.
  String get displayLabel => appLang == 'en' ? labelEn : label;
  List<String> get steps => appLang == 'en' && stepsEn.isNotEmpty ? stepsEn : stepsVi;
  List<String> get tips => appLang == 'en' && tipsEn.isNotEmpty ? tipsEn : tipsVi;

  static List<PoseRule> parse(Map<String, dynamic> j) => [
    for (final r in (j['rules'] as List))
      PoseRule.fromJson(r as Map<String, dynamic>),
  ];

  static Future<List<PoseRule>>? _cache;

  /// Thử API (/pose-rules), rơi về asset khi API lỗi hoặc rỗng. Thiếu cả hai -> danh sách rỗng (bài không có luật).
  static Future<List<PoseRule>> load() => _cache ??= _load();

  static Future<List<PoseRule>> _load() async {
    try {
      final rules = parse(await ApiService.getPoseRules());
      if (rules.isNotEmpty) return rules;
    } catch (_) {}
    // API lỗi hoặc trả rỗng (DB chưa seed) -> dùng luật đóng gói trong asset.
    try {
      return parse(
        jsonDecode(await rootBundle.loadString('assets/data/pose_rules.json'))
            as Map<String, dynamic>,
      );
    } catch (_) {
      _cache = null; // cho phép thử lại lần sau
      return [];
    }
  }

  static Future<PoseRule?> forExercise(String id) async {
    for (final r in await load()) {
      if (r.exerciseId == id) return r;
    }
    return null;
  }
}
