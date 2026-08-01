import 'package:flutter/material.dart';
import 'logic.dart';
import 'models.dart';
import 'theme.dart';

/// 種目マスタ。旧 GYMGO の部位別メニュー構成を踏襲している。
class ExerciseMaster {
  static const List<Exercise> all = [
    // ── 胸 ──────────────────────────────
    Exercise(
      id: 'bench_press',
      name: 'ベンチプレス',
      nameEn: 'BENCH PRESS',
      group: MuscleGroup.chest,
      priority: Priority.high,
      description: '胸の中央部を最も強く刺激する基本種目。上半身の力の指標にもなる。',
      formTips: ['肩甲骨を寄せてベンチに固定する', 'バーは胸の中央、乳首の高さに下ろす', '肘は真横ではなく45度に開く'],
      seedOneRm: 62,
    ),
    Exercise(
      id: 'dumbbell_fly',
      name: 'ダンベルフライ',
      nameEn: 'DUMBBELL FLY',
      group: MuscleGroup.chest,
      priority: Priority.mid,
      description: '胸を大きく開いて広げる種目。ベンチプレスで届かない外側に効く。',
      formTips: ['肘は軽く曲げたまま固定する', '胸のストレッチを感じるところまで下ろす', '重量より可動域を優先する'],
      seedOneRm: 22,
    ),
    Exercise(
      id: 'chest_press',
      name: 'チェストプレス',
      nameEn: 'CHEST PRESS',
      group: MuscleGroup.chest,
      priority: Priority.mid,
      description: 'マシンで軌道が固定されるため、フォームが安定しない初期におすすめ。',
      formTips: ['シートの高さを胸の中央に合わせる', '肘を伸ばし切らず、手前で止める'],
      seedOneRm: 45,
    ),
    Exercise(
      id: 'push_up',
      name: 'プッシュアップ',
      nameEn: 'PUSH UP',
      group: MuscleGroup.chest,
      priority: Priority.low,
      description: '自重で行う定番種目。仕上げの追い込みに使う。',
      formTips: ['体を一直線に保つ', '肩がすくまないように下げる'],
      seedOneRm: 0,
      usesWeight: false,
    ),

    // ── 背中 ────────────────────────────
    Exercise(
      id: 'deadlift',
      name: 'デッドリフト',
      nameEn: 'DEADLIFT',
      group: MuscleGroup.back,
      priority: Priority.high,
      description: '背中全体と下半身を同時に使う、最も高重量を扱える種目。',
      formTips: ['背中を丸めない（最重要）', 'バーは体の近くを通す', '腰ではなく脚で床を押す意識'],
      seedOneRm: 95,
    ),
    Exercise(
      id: 'lat_pulldown',
      name: 'ラットプルダウン',
      nameEn: 'LAT PULLDOWN',
      group: MuscleGroup.back,
      priority: Priority.high,
      description: '背中の広がりを作る種目。懸垂ができない段階でも取り組める。',
      formTips: ['胸を張って鎖骨に向かって引く', '腕ではなく肘で引く意識', '戻すときもゆっくり効かせる'],
      seedOneRm: 52,
    ),
    Exercise(
      id: 'seated_row',
      name: 'シーテッドロー',
      nameEn: 'SEATED ROW',
      group: MuscleGroup.back,
      priority: Priority.mid,
      description: '背中の厚みを作る種目。姿勢改善にも効果が出やすい。',
      formTips: ['みぞおちに向かって引く', '肩甲骨を寄せきってから戻す'],
      seedOneRm: 48,
    ),
    Exercise(
      id: 'chin_up',
      name: '懸垂',
      nameEn: 'CHIN UP',
      group: MuscleGroup.back,
      priority: Priority.low,
      description: '自重の背中種目。回数が伸びると成長が実感しやすい。',
      formTips: ['反動を使わない', '顎がバーを越えるまで引く'],
      seedOneRm: 0,
      usesWeight: false,
    ),

    // ── 脚 ──────────────────────────────
    Exercise(
      id: 'squat',
      name: 'スクワット',
      nameEn: 'SQUAT',
      group: MuscleGroup.legs,
      priority: Priority.high,
      description: '下半身全体を鍛える基本種目。消費カロリーが大きく、ダイエットにも有効。',
      formTips: ['膝がつま先より内に入らないようにする', '太ももが床と平行になるまで下ろす', '背中は反らせすぎない'],
      seedOneRm: 80,
    ),
    Exercise(
      id: 'leg_press',
      name: 'レッグプレス',
      nameEn: 'LEG PRESS',
      group: MuscleGroup.legs,
      priority: Priority.high,
      description: '腰への負担が少なく、高重量を安全に扱える脚のマシン種目。',
      formTips: ['膝を伸ばし切らない', '足の裏全体で押す'],
      seedOneRm: 130,
    ),
    Exercise(
      id: 'leg_extension',
      name: 'レッグエクステンション',
      nameEn: 'LEG EXTENSION',
      group: MuscleGroup.legs,
      priority: Priority.mid,
      description: '太もも前面を集中的に鍛える種目。',
      formTips: ['上げきった位置で1秒止める', '反動で振り上げない'],
      seedOneRm: 42,
    ),
    Exercise(
      id: 'leg_curl',
      name: 'レッグカール',
      nameEn: 'LEG CURL',
      group: MuscleGroup.legs,
      priority: Priority.mid,
      description: '太もも裏（ハムストリングス）を鍛える種目。前面とバランスを取る。',
      formTips: ['お尻が浮かないように固定する', '戻すときはゆっくり'],
      seedOneRm: 38,
    ),

    // ── 肩 ──────────────────────────────
    Exercise(
      id: 'shoulder_press',
      name: 'ショルダープレス',
      nameEn: 'SHOULDER PRESS',
      group: MuscleGroup.shoulders,
      priority: Priority.high,
      description: '肩全体を鍛える基本種目。上半身の見た目を大きく変える。',
      formTips: ['腰を反らせすぎない', '肘を真下に落とす'],
      seedOneRm: 38,
    ),
    Exercise(
      id: 'side_raise',
      name: 'サイドレイズ',
      nameEn: 'SIDE RAISE',
      group: MuscleGroup.shoulders,
      priority: Priority.mid,
      description: '肩幅を広く見せる種目。軽い重量で丁寧に効かせる。',
      formTips: ['小指側から上げる意識', '肩をすくめない', '重すぎる重量は逆効果'],
      seedOneRm: 10,
    ),
    Exercise(
      id: 'rear_raise',
      name: 'リアレイズ',
      nameEn: 'REAR RAISE',
      group: MuscleGroup.shoulders,
      priority: Priority.low,
      description: '肩の後ろ側を鍛える種目。姿勢が良く見えるようになる。',
      formTips: ['上体を前に倒して行う', '肘を引くように上げる'],
      seedOneRm: 8,
    ),

    // ── 腕 ──────────────────────────────
    Exercise(
      id: 'arm_curl',
      name: 'アームカール',
      nameEn: 'ARM CURL',
      group: MuscleGroup.arms,
      priority: Priority.high,
      description: '力こぶを作る代表種目。変化が目に見えやすくモチベーションになりやすい。',
      formTips: ['肘を体の横に固定する', '反動を使わない'],
      seedOneRm: 18,
    ),
    Exercise(
      id: 'triceps_extension',
      name: 'トライセプスエクステンション',
      nameEn: 'TRICEPS EXTENSION',
      group: MuscleGroup.arms,
      priority: Priority.mid,
      description: '二の腕の裏側を鍛える種目。腕を太くしたいならこちらが本命。',
      formTips: ['肘の位置を動かさない', '伸ばしきったところで止める'],
      seedOneRm: 16,
    ),
    Exercise(
      id: 'pushdown',
      name: 'ケーブルプッシュダウン',
      nameEn: 'PUSHDOWN',
      group: MuscleGroup.arms,
      priority: Priority.low,
      description: 'ケーブルで負荷が抜けにくい二の腕の種目。',
      formTips: ['脇を締める', '上体を前に倒しすぎない'],
      seedOneRm: 24,
    ),

    // ── 有酸素・体幹 ────────────────────
    Exercise(
      id: 'treadmill',
      name: 'トレッドミル',
      nameEn: 'TREADMILL',
      group: MuscleGroup.cardio,
      priority: Priority.mid,
      description: 'ダイエット目的の有酸素運動。筋トレ後に行うと脂肪燃焼に有利。',
      formTips: ['会話ができる程度の強度を保つ', '20分以上を目安に'],
      seedOneRm: 0,
      usesWeight: false,
      defaultSets: 1,
    ),
    Exercise(
      id: 'bike',
      name: 'エアロバイク',
      nameEn: 'AERO BIKE',
      group: MuscleGroup.cardio,
      priority: Priority.mid,
      description: '膝への負担が少ない有酸素運動。体重が重い時期でも取り組みやすい。',
      formTips: ['サドルの高さを合わせる', '一定のペースを保つ'],
      seedOneRm: 0,
      usesWeight: false,
      defaultSets: 1,
    ),
    Exercise(
      id: 'reverse_crunch',
      name: 'リバースクランチ',
      nameEn: 'REVERSE CRUNCH',
      group: MuscleGroup.cardio,
      priority: Priority.mid,
      description: '下腹部に効く体幹種目。自重で行える。',
      formTips: ['反動をつけずに骨盤を丸める', '足を下ろしきらない'],
      seedOneRm: 0,
      usesWeight: false,
    ),
    Exercise(
      id: 'crunch',
      name: 'クランチ',
      nameEn: 'CRUNCH',
      group: MuscleGroup.cardio,
      priority: Priority.low,
      description: '腹直筋の基本種目。仕上げに行う。',
      formTips: ['背中を丸めて起こす', '首を引っ張らない'],
      seedOneRm: 0,
      usesWeight: false,
    ),
  ];

  static Exercise byId(String id) => all.firstWhere((e) => e.id == id);

  static List<Exercise> byGroup(MuscleGroup g) =>
      all.where((e) => e.group == g).toList();
}

/// メニューのローテーション。「今日は何をやるか」を自動で決めるための定義。
class MenuTemplate {
  const MenuTemplate({
    required this.title,
    required this.subtitle,
    required this.exerciseIds,
    required this.groups,
  });

  final String title;
  final String subtitle;
  final List<String> exerciseIds;
  final List<MuscleGroup> groups;

  /// 筋肥大の部位別ローテーション（旧 GYMGO の部位別メニューを踏襲）
  static const List<MenuTemplate> hypertrophy = [
    MenuTemplate(
      title: 'CHEST DAY',
      subtitle: '胸の日',
      exerciseIds: ['bench_press', 'chest_press', 'dumbbell_fly', 'push_up'],
      groups: [MuscleGroup.chest],
    ),
    MenuTemplate(
      title: 'BACK DAY',
      subtitle: '背中の日',
      exerciseIds: ['deadlift', 'lat_pulldown', 'seated_row', 'chin_up'],
      groups: [MuscleGroup.back],
    ),
    MenuTemplate(
      title: 'LEG DAY',
      subtitle: '脚の日',
      exerciseIds: ['squat', 'leg_press', 'leg_extension', 'leg_curl'],
      groups: [MuscleGroup.legs],
    ),
    MenuTemplate(
      title: 'SHOULDER & ARMS',
      subtitle: '肩と腕の日',
      exerciseIds: [
        'shoulder_press',
        'side_raise',
        'arm_curl',
        'triceps_extension',
      ],
      groups: [MuscleGroup.shoulders, MuscleGroup.arms],
    ),
  ];

  /// ダイエットは上半身 / 下半身の2分割（旧 GYMGO のダイエットメニュー構成）
  static const List<MenuTemplate> diet = [
    MenuTemplate(
      title: 'UPPER BODY',
      subtitle: '上半身の日',
      exerciseIds: ['chest_press', 'lat_pulldown', 'shoulder_press', 'bike'],
      groups: [MuscleGroup.chest, MuscleGroup.back, MuscleGroup.shoulders],
    ),
    MenuTemplate(
      title: 'LOWER BODY',
      subtitle: '下半身の日',
      exerciseIds: ['squat', 'leg_press', 'leg_curl', 'treadmill'],
      groups: [MuscleGroup.legs],
    ),
  ];

  static List<MenuTemplate> forGoal(Goal goal) =>
      goal == Goal.hypertrophy ? hypertrophy : diet;
}

/// バッジ定義。継続の報酬として機能させる。
class BadgeMaster {
  static const List<BadgeDef> all = [
    BadgeDef(
      id: 'first_step',
      name: 'はじめの一歩',
      description: '初めてトレーニングを完了した',
      icon: Icons.flag_rounded,
      color: GgColors.neonBright,
    ),
    BadgeDef(
      id: 'streak_3',
      name: '3日連続',
      description: '3日続けてトレーニングした',
      icon: Icons.local_fire_department_rounded,
      color: GgColors.gold,
    ),
    BadgeDef(
      id: 'streak_7',
      name: '週間皆勤',
      description: '7日続けてトレーニングした',
      icon: Icons.whatshot_rounded,
      color: GgColors.danger,
    ),
    BadgeDef(
      id: 'count_10',
      name: '10回達成',
      description: '通算10回トレーニングした',
      icon: Icons.military_tech_rounded,
      color: GgColors.neon,
    ),
    BadgeDef(
      id: 'count_50',
      name: '50回達成',
      description: '通算50回トレーニングした',
      icon: Icons.workspace_premium_rounded,
      color: GgColors.gold,
    ),
    BadgeDef(
      id: 'ton_1',
      name: '1トンリフター',
      description: '総挙上量が1,000kgを突破した',
      icon: Icons.fitness_center_rounded,
      color: GgColors.success,
    ),
    BadgeDef(
      id: 'ton_100',
      name: '100トンリフター',
      description: '総挙上量が100,000kgを突破した',
      icon: Icons.shield_rounded,
      color: GgColors.gold,
    ),
    BadgeDef(
      id: 'record_10',
      name: 'ブレイクスルー',
      description: '推定MAXを通算10回更新した',
      icon: Icons.trending_up_rounded,
      color: GgColors.success,
    ),
    BadgeDef(
      id: 'all_parts',
      name: 'オールラウンダー',
      description: '5部位すべてをトレーニングした',
      icon: Icons.hexagon_rounded,
      color: GgColors.neonBright,
    ),
    BadgeDef(
      id: 'squat_100',
      name: '三桁スクワット',
      description: 'スクワットの推定MAXが100kgを突破した',
      icon: Icons.terrain_rounded,
      color: GgColors.danger,
    ),
  ];

  static BadgeDef byId(String id) => all.firstWhere((b) => b.id == id);
}

/// デモ用の初期データ。
///
/// 「開いた瞬間からグラフとレーダーチャートが埋まっている」状態を作るため、
/// 直近約5週間の履歴を、推定MAXが緩やかに右肩上がりになるよう生成する。
class SeedData {
  /// 何日前にトレーニングしたか。末尾が 3, 2, 1 なので連続記録は3日になる。
  static const List<int> _daysAgo = [
    34, 32, 31, 29, 27, 26, 24, 22, 21, 19, //
    17, 16, 14, 12, 11, 9, 8, 6, 5, 3, 2, 1,
  ];

  static (List<WorkoutSession>, List<OneRmRecord>) build(DateTime now) {
    final sessions = <WorkoutSession>[];
    final records = <OneRmRecord>[];
    final lastOneRm = <String, double>{};

    final today = DateTime(now.year, now.month, now.day);
    const goal = Goal.hypertrophy;
    final templates = MenuTemplate.hypertrophy;

    for (var i = 0; i < _daysAgo.length; i++) {
      final date = today.subtract(Duration(days: _daysAgo[i]));
      final template = templates[i % templates.length];

      // 期間の始めは 82%、最新で 100% になるように伸ばしていく
      final progress = i / (_daysAgo.length - 1);
      final factor = 0.82 + 0.18 * progress;

      // 4種目中、たまに3種目で切り上げる（達成率に変化をつける）
      final doneCount = (i % 5 == 3) ? 3 : 4;
      final logs = <ExerciseLog>[];

      for (var j = 0; j < doneCount; j++) {
        final ex = ExerciseMaster.byId(template.exerciseIds[j]);

        if (!ex.usesWeight) {
          final reps = 12 + (i % 4) * 2;
          logs.add(
            ExerciseLog(
              exerciseId: ex.id,
              sets: List.generate(
                ex.defaultSets,
                (_) => SetRecord(weightKg: 0, reps: reps),
              ),
            ),
          );
          continue;
        }

        final oneRm = (ex.seedOneRm * factor).floorToDouble();
        final prev = lastOneRm[ex.id];
        if (prev == null || oneRm > prev) {
          records.add(OneRmRecord(exerciseId: ex.id, kg: oneRm, date: date));
          lastOneRm[ex.id] = oneRm;
        }

        final weight = LoadCalculator.recommendedWeight(oneRm, goal);
        final sets = <SetRecord>[];
        for (var s = 0; s < ex.defaultSets; s++) {
          // セットが進むほど回数は少し落ちる（現実に近い記録にする）
          final reps = (goal.targetReps - s).clamp(goal.minReps, goal.maxReps);
          sets.add(SetRecord(weightKg: weight, reps: reps));
        }
        logs.add(ExerciseLog(exerciseId: ex.id, sets: sets));
      }

      sessions.add(
        WorkoutSession(
          date: date,
          goal: goal,
          plannedExerciseIds: template.exerciseIds,
          logs: logs,
          memo: i == _daysAgo.length - 1 ? '調子が良かった。次はもう少し上げられそう。' : '',
        ),
      );
    }

    return (sessions, records);
  }
}
