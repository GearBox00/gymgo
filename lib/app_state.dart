import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'logic.dart';
import 'models.dart';

/// ワークアウト完了時の結果。完了画面の演出は、すべてこれを元に組み立てる。
class WorkoutResult {
  WorkoutResult({
    required this.session,
    required this.oneRmChanges,
    required this.newBadgeIds,
  });

  final WorkoutSession session;

  /// 推定MAXが更新された種目 → (更新前, 更新後)
  final Map<String, (double before, double after)> oneRmChanges;
  final List<String> newBadgeIds;
}

/// アプリ全体の状態。外部の状態管理パッケージは使わず、
/// ChangeNotifier + InheritedNotifier だけで完結させている。
class AppState extends ChangeNotifier {
  AppState();

  static const _prefsKey = 'gymgo_state_v1';

  bool onboarded = false;
  Goal goal = Goal.hypertrophy;
  int weeklyGoal = 4;
  int intervalSeconds = 90;

  List<WorkoutSession> sessions = [];
  List<OneRmRecord> oneRmRecords = [];
  Set<String> unlockedBadgeIds = {};

  SharedPreferences? _prefs;

  // ─────────────────────────────────────────────
  // 初期化・永続化
  // ─────────────────────────────────────────────

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs?.getString(_prefsKey);
      if (raw != null) {
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
        return;
      }
    } catch (_) {
      // ブラウザのストレージが使えない環境でも、デモとしては動かしたい
    }
    seed();
  }

  /// デモ用の初期データを流し込む。
  void seed() {
    final now = DateTime.now();
    final (s, r) = SeedData.build(now);
    sessions = s;
    oneRmRecords = r;
    goal = Goal.hypertrophy;
    intervalSeconds = goal.intervalSeconds;
    weeklyGoal = 4;
    onboarded = false;
    unlockedBadgeIds = evaluateBadges().toSet();
    _save();
  }

  Future<void> resetToSeed() async {
    seed();
    notifyListeners();
  }

  void _save() {
    try {
      _prefs?.setString(_prefsKey, jsonEncode(_toJson()));
    } catch (_) {
      // 保存に失敗してもアプリは動き続ける
    }
  }

  Map<String, dynamic> _toJson() => {
    'onboarded': onboarded,
    'goal': goal.name,
    'weeklyGoal': weeklyGoal,
    'intervalSeconds': intervalSeconds,
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'oneRm': oneRmRecords.map((e) => e.toJson()).toList(),
    'badges': unlockedBadgeIds.toList(),
  };

  void _fromJson(Map<String, dynamic> j) {
    onboarded = j['onboarded'] as bool? ?? false;
    goal = Goal.values.firstWhere(
      (g) => g.name == j['goal'],
      orElse: () => Goal.hypertrophy,
    );
    weeklyGoal = j['weeklyGoal'] as int? ?? 4;
    intervalSeconds = j['intervalSeconds'] as int? ?? goal.intervalSeconds;
    sessions = (j['sessions'] as List? ?? [])
        .map((e) => WorkoutSession.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    oneRmRecords = (j['oneRm'] as List? ?? [])
        .map((e) => OneRmRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    unlockedBadgeIds = (j['badges'] as List? ?? []).cast<String>().toSet();
  }

  // ─────────────────────────────────────────────
  // 設定変更
  // ─────────────────────────────────────────────

  void completeOnboarding(Goal selected) {
    goal = selected;
    intervalSeconds = selected.intervalSeconds;
    onboarded = true;
    _save();
    notifyListeners();
  }

  void setGoal(Goal g) {
    goal = g;
    intervalSeconds = g.intervalSeconds;
    _save();
    notifyListeners();
  }

  void setIntervalSeconds(int s) {
    intervalSeconds = s;
    _save();
    notifyListeners();
  }

  void setWeeklyGoal(int n) {
    weeklyGoal = n;
    _save();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // 推定MAX（成長ループの中心）
  // ─────────────────────────────────────────────

  /// 現在の推定MAX。記録がなければ種目の初期値を使う。
  double currentOneRm(String exerciseId) {
    final rs = oneRmRecords.where((r) => r.exerciseId == exerciseId).toList();
    if (rs.isEmpty) return ExerciseMaster.byId(exerciseId).seedOneRm;
    rs.sort((a, b) => a.date.compareTo(b.date));
    return rs.last.kg;
  }

  /// 指定日時点での推定MAX。「先月と比べてどれだけ伸びたか」の算出に使う。
  double oneRmAt(String exerciseId, DateTime at) {
    final rs =
        oneRmRecords
            .where((r) => r.exerciseId == exerciseId && !r.date.isAfter(at))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    if (rs.isEmpty) {
      // その時点の記録がなければ、最初の記録値を初期値とみなす
      final all =
          oneRmRecords.where((r) => r.exerciseId == exerciseId).toList()
            ..sort((a, b) => a.date.compareTo(b.date));
      return all.isEmpty
          ? ExerciseMaster.byId(exerciseId).seedOneRm
          : all.first.kg;
    }
    return rs.last.kg;
  }

  /// 種目ごとの推定MAX推移（グラフ用）。
  List<OneRmRecord> oneRmHistory(String exerciseId) {
    final rs = oneRmRecords.where((r) => r.exerciseId == exerciseId).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return rs;
  }

  /// 現在の目的に対する推奨重量。ホーム・メニュー・実行画面すべてで使う。
  double recommendedWeight(String exerciseId) =>
      LoadCalculator.recommendedWeight(currentOneRm(exerciseId), goal);

  /// 推定MAXを手動で更新（STRENGTH 画面の測定モード）。
  void updateOneRm(String exerciseId, double kg, {DateTime? at}) {
    oneRmRecords.add(
      OneRmRecord(
        exerciseId: exerciseId,
        kg: kg,
        date: at ?? DateTime.now(),
      ),
    );
    _unlockNewBadges();
    _save();
    notifyListeners();
  }

  /// 部位ごとの強さ（0.0〜1.0）。レーダーチャートの各頂点になる。
  double groupStrength(MuscleGroup g, {DateTime? at}) {
    final exs = ExerciseMaster.byGroup(g).where((e) => e.usesWeight).toList();
    if (exs.isEmpty || g.radarScale <= 0) return 0;
    var sum = 0.0;
    for (final e in exs) {
      sum += at == null ? currentOneRm(e.id) : oneRmAt(e.id, at);
    }
    return (sum / g.radarScale).clamp(0.0, 1.0);
  }

  // ─────────────────────────────────────────────
  // 継続の指標
  // ─────────────────────────────────────────────

  int get streak => StreakCalculator.currentStreak(sessions, DateTime.now());
  int get longestStreak => StreakCalculator.longestStreak(sessions);
  int get weeklyDone =>
      StreakCalculator.sessionsThisWeek(sessions, DateTime.now());
  List<bool> get weekPattern =>
      StreakCalculator.weekPattern(sessions, DateTime.now());
  double get totalVolume => sessions.fold(0.0, (a, s) => a + s.volume);
  int get totalSessions => sessions.length;
  int get recordUpdateCount => oneRmRecords.length;

  bool get doneToday {
    final now = DateTime.now();
    return sessions.any(
      (s) =>
          s.date.year == now.year &&
          s.date.month == now.month &&
          s.date.day == now.day,
    );
  }

  List<WorkoutSession> sessionsOn(DateTime day) => sessions
      .where(
        (s) =>
            s.date.year == day.year &&
            s.date.month == day.month &&
            s.date.day == day.day,
      )
      .toList();

  // ─────────────────────────────────────────────
  // 今日のメニュー
  // ─────────────────────────────────────────────

  /// 前回やった部位の次を自動で選ぶ。ユーザーに「何をやるか」を考えさせない。
  MenuTemplate get todayTemplate {
    final templates = MenuTemplate.forGoal(goal);
    if (sessions.isEmpty) return templates.first;

    final sorted = [...sessions]..sort((a, b) => a.date.compareTo(b.date));
    final last = sorted.last;
    final idx = templates.indexWhere(
      (t) => _sameIds(t.exerciseIds, last.plannedExerciseIds),
    );
    if (idx < 0) return templates.first;
    return templates[(idx + 1) % templates.length];
  }

  static bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// 直近で同じ種目を行ったときの重量（実行画面の初期値の裏付けに使う）。
  double? lastUsedWeight(String exerciseId) {
    final sorted = [...sessions]..sort((a, b) => b.date.compareTo(a.date));
    for (final s in sorted) {
      for (final l in s.logs) {
        if (l.exerciseId == exerciseId && l.sets.isNotEmpty) {
          return l.sets.first.weightKg;
        }
      }
    }
    return null;
  }

  // ─────────────────────────────────────────────
  // ワークアウト完了
  // ─────────────────────────────────────────────

  /// 記録を確定し、推定MAXの更新とバッジ判定までを行う。
  WorkoutResult completeWorkout({
    required List<String> plannedIds,
    required List<ExerciseLog> logs,
    String memo = '',
  }) {
    final now = DateTime.now();
    final changes = <String, (double, double)>{};

    // 記録から推定MAXを算出し、これまでを上回っていれば更新する
    for (final log in logs) {
      final ex = ExerciseMaster.byId(log.exerciseId);
      if (!ex.usesWeight) continue;

      var best = 0.0;
      for (final s in log.sets) {
        final est = LoadCalculator.estimateOneRm(s.weightKg, s.reps);
        if (est > best) best = est;
      }
      final before = currentOneRm(log.exerciseId);
      if (best > before) {
        oneRmRecords.add(
          OneRmRecord(exerciseId: log.exerciseId, kg: best, date: now),
        );
        changes[log.exerciseId] = (before, best);
      }
    }

    final session = WorkoutSession(
      date: now,
      goal: goal,
      plannedExerciseIds: plannedIds,
      logs: logs,
      memo: memo,
    );
    sessions.add(session);

    final newBadges = _unlockNewBadges();
    _save();
    notifyListeners();

    return WorkoutResult(
      session: session,
      oneRmChanges: changes,
      newBadgeIds: newBadges,
    );
  }

  /// 完了画面から、その日の記録にメモを添える。
  void updateSessionMemo(WorkoutSession target, String memo) {
    final i = sessions.indexOf(target);
    if (i < 0) return;
    sessions[i] = WorkoutSession(
      date: target.date,
      goal: target.goal,
      plannedExerciseIds: target.plannedExerciseIds,
      logs: target.logs,
      memo: memo,
    );
    _save();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // バッジ判定
  // ─────────────────────────────────────────────

  /// 現時点で獲得条件を満たしているバッジ。
  List<String> evaluateBadges() {
    final earned = <String>[];
    final count = sessions.length;
    final volume = totalVolume;

    if (count >= 1) earned.add('first_step');
    if (longestStreak >= 3) earned.add('streak_3');
    if (longestStreak >= 7) earned.add('streak_7');
    if (count >= 10) earned.add('count_10');
    if (count >= 50) earned.add('count_50');
    if (volume >= 1000) earned.add('ton_1');
    if (volume >= 100000) earned.add('ton_100');
    if (oneRmRecords.length >= 10) earned.add('record_10');
    if (currentOneRm('squat') >= 100) earned.add('squat_100');

    final trained = <MuscleGroup>{};
    for (final s in sessions) {
      for (final l in s.logs) {
        trained.add(ExerciseMaster.byId(l.exerciseId).group);
      }
    }
    final mainParts = MuscleGroup.values.where((g) => g.inRadar);
    if (mainParts.every(trained.contains)) earned.add('all_parts');

    return earned;
  }

  List<String> _unlockNewBadges() {
    final earned = evaluateBadges();
    final fresh = earned.where((b) => !unlockedBadgeIds.contains(b)).toList();
    unlockedBadgeIds.addAll(fresh);
    return fresh;
  }
}

/// AppState をツリーに配る。Provider などの外部パッケージは使わない。
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope が見つかりません');
    return scope!.notifier!;
  }
}
