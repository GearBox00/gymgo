import 'package:flutter/material.dart';
import 'theme.dart';

/// トレーニングの目的。旧 GYMGO の「ダイエット / 筋肥大」ガイドラインを継承。
/// この選択によって、目標回数・適正負荷の%・インターバル秒数が変わる。
enum Goal {
  hypertrophy('筋肥大', 8, 12, 10, 90),
  diet('ダイエット', 15, 20, 15, 60);

  const Goal(
    this.label,
    this.minReps,
    this.maxReps,
    this.targetReps,
    this.intervalSeconds,
  );

  final String label;

  /// 目的別の目標回数レンジ（筋肥大 8〜12回 / ダイエット 15〜20回）
  final int minReps;
  final int maxReps;

  /// 推奨重量を算出する基準回数
  final int targetReps;

  /// 既定のインターバル秒数
  final int intervalSeconds;

  String get repRangeLabel => '$minReps〜$maxReps回';
}

/// 部位。旧 GYMGO の部位別メニュー（胸・背中・脚・肩・腕）を継承。
enum MuscleGroup {
  chest('胸', 'CHEST', true, 120),
  back('背中', 'BACK', true, 140),
  legs('脚', 'LEGS', true, 200),
  shoulders('肩', 'SHOULDER', true, 80),
  arms('腕', 'ARMS', true, 60),
  cardio('有酸素・体幹', 'CARDIO / CORE', false, 0);

  const MuscleGroup(this.label, this.labelEn, this.inRadar, this.radarScale);

  final String label;
  final String labelEn;

  /// STRENGTH 画面のレーダーチャートに出すか（有酸素は対象外）
  final bool inRadar;

  /// レーダーの正規化スケール。この値を 100% として面積を描く。
  final double radarScale;

  /// ダイエット目的での分類（上半身 / 下半身）
  bool get isUpperBody =>
      this == chest || this == back || this == shoulders || this == arms;
}

/// 種目の優先度。旧 GYMGO の ◎ / ○ / △ 表記を継承。
enum Priority {
  high('◎', '必須', GgColors.gold),
  mid('○', '推奨', GgColors.neonBright),
  low('△', '余裕があれば', GgColors.textFaint);

  const Priority(this.mark, this.label, this.color);
  final String mark;
  final String label;
  final Color color;
}

/// 種目マスタ。
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.group,
    required this.priority,
    required this.description,
    required this.formTips,
    required this.seedOneRm,
    this.usesWeight = true,
    this.defaultSets = 3,
  });

  final String id;
  final String name;
  final String nameEn;
  final MuscleGroup group;
  final Priority priority;
  final String description;
  final List<String> formTips;

  /// デモ用の初期推定MAX（kg）
  final double seedOneRm;

  /// 自重・有酸素種目は重量を扱わない
  final bool usesWeight;
  final int defaultSets;
}

/// 1セットの記録。
class SetRecord {
  SetRecord({required this.weightKg, required this.reps});

  final double weightKg;
  final int reps;

  double get volume => weightKg * reps;

  Map<String, dynamic> toJson() => {'w': weightKg, 'r': reps};
  factory SetRecord.fromJson(Map<String, dynamic> j) =>
      SetRecord(weightKg: (j['w'] as num).toDouble(), reps: j['r'] as int);
}

/// 1種目分の記録（複数セット）。
class ExerciseLog {
  ExerciseLog({required this.exerciseId, required this.sets});

  final String exerciseId;
  final List<SetRecord> sets;

  double get volume => sets.fold(0.0, (a, s) => a + s.volume);

  Map<String, dynamic> toJson() => {
    'e': exerciseId,
    's': sets.map((s) => s.toJson()).toList(),
  };
  factory ExerciseLog.fromJson(Map<String, dynamic> j) => ExerciseLog(
    exerciseId: j['e'] as String,
    sets: (j['s'] as List)
        .map((e) => SetRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}

/// 1回のトレーニング（1日分）。
class WorkoutSession {
  WorkoutSession({
    required this.date,
    required this.goal,
    required this.plannedExerciseIds,
    required this.logs,
    this.memo = '',
  });

  final DateTime date;
  final Goal goal;

  /// 予定していた種目（達成率の分母）
  final List<String> plannedExerciseIds;
  final List<ExerciseLog> logs;
  final String memo;

  double get volume => logs.fold(0.0, (a, l) => a + l.volume);

  /// 達成率。旧 GYMGO 仕様「メニュー5・実施4で80%」を踏襲。
  double get achievementRate => plannedExerciseIds.isEmpty
      ? 0
      : logs.length / plannedExerciseIds.length;

  int get totalSets => logs.fold(0, (a, l) => a + l.sets.length);

  Map<String, dynamic> toJson() => {
    'd': date.toIso8601String(),
    'g': goal.name,
    'p': plannedExerciseIds,
    'l': logs.map((l) => l.toJson()).toList(),
    'm': memo,
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> j) => WorkoutSession(
    date: DateTime.parse(j['d'] as String),
    goal: Goal.values.firstWhere(
      (g) => g.name == j['g'],
      orElse: () => Goal.hypertrophy,
    ),
    plannedExerciseIds: (j['p'] as List).cast<String>(),
    logs: (j['l'] as List)
        .map((e) => ExerciseLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    memo: (j['m'] ?? '') as String,
  );
}

/// 推定MAX（1RM）の更新履歴。成長の可視化はすべてこれが元になる。
class OneRmRecord {
  OneRmRecord({
    required this.exerciseId,
    required this.kg,
    required this.date,
  });

  final String exerciseId;
  final double kg;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'e': exerciseId,
    'k': kg,
    'd': date.toIso8601String(),
  };
  factory OneRmRecord.fromJson(Map<String, dynamic> j) => OneRmRecord(
    exerciseId: j['e'] as String,
    kg: (j['k'] as num).toDouble(),
    date: DateTime.parse(j['d'] as String),
  );
}

/// バッジ（継続の報酬）。
class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
}
