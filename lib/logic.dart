import 'dart:math' as math;
import 'models.dart';

/// 適正負荷の計算。
///
/// 旧 GYMGO の資料にあった計算方法をそのまま実装している。
///
///   1. 扱えた重量と回数を入力する
///   2. 回数別のパーセンテージ表を当てはめて 推定MAX（1RM）を求める
///   3. 推定MAXに目的別のパーセンテージを掛けて適正負荷を出す
///
/// 【計算例】20kg で 15回 挙げられた → 8回設定の適正負荷は？
///   15回のパーセンテージは 70%
///   20 ÷ 0.70 = 28.57… → 小数第一位を切り捨てて 推定MAX = 28kg
///   8回のパーセンテージは 80%
///   28 × 0.80 = 22.4 → 切り捨てて 22kg  ← 適正負荷
class LoadCalculator {
  /// 回数別パーセンテージ表。
  ///
  /// ⚠️ この値は旧案件の資料に基づく独自基準です。
  /// 先方に別の基準表がある場合は、ここを差し替えるだけで全画面に反映されます。
  static const Map<int, double> percentTable = {
    1: 100,
    2: 95,
    3: 93,
    4: 90,
    5: 87,
    6: 85,
    7: 83,
    8: 80,
    9: 77,
    10: 75,
    12: 72,
    15: 70,
    20: 60,
  };

  /// 表にない回数（11, 13, 14, 16〜19回など）は前後の値から線形補間する。
  static double percentForReps(int reps) {
    final r = reps.clamp(1, 20);
    if (percentTable.containsKey(r)) return percentTable[r]!;

    final keys = percentTable.keys.toList()..sort();
    int lower = keys.first;
    int upper = keys.last;
    for (final k in keys) {
      if (k <= r) lower = k;
      if (k >= r) {
        upper = k;
        break;
      }
    }
    if (lower == upper) return percentTable[lower]!;

    final lo = percentTable[lower]!;
    final hi = percentTable[upper]!;
    final t = (r - lower) / (upper - lower);
    return lo + (hi - lo) * t;
  }

  /// 推定MAX（1RM）を求める。小数第一位以下は切り捨て。
  static double estimateOneRm(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0;
    final pct = percentForReps(reps) / 100.0;
    return (weightKg / pct).floorToDouble();
  }

  /// 推定MAXから、指定回数をこなせる適正負荷を求める。小数第一位以下は切り捨て。
  static double weightForReps(double oneRmKg, int reps) {
    if (oneRmKg <= 0) return 0;
    final pct = percentForReps(reps) / 100.0;
    return (oneRmKg * pct).floorToDouble();
  }

  /// 目的（筋肥大 / ダイエット）に応じた推奨重量。
  static double recommendedWeight(double oneRmKg, Goal goal) =>
      weightForReps(oneRmKg, goal.targetReps);

  /// 目的のレンジ両端の重量（例：筋肥大なら 8回時と12回時）。
  static (double heavy, double light) rangeWeights(double oneRmKg, Goal goal) =>
      (
        weightForReps(oneRmKg, goal.minReps),
        weightForReps(oneRmKg, goal.maxReps),
      );
}

/// 継続に関わる集計。
class StreakCalculator {
  static DateTime _d(DateTime t) => DateTime(t.year, t.month, t.day);

  /// 連続日数。今日または昨日を起点に、途切れるまで遡って数える。
  /// （今日まだやっていなくても、昨日までの連続は保持される＝続ける気を折らない）
  static int currentStreak(List<WorkoutSession> sessions, DateTime now) {
    if (sessions.isEmpty) return 0;
    final days = sessions.map((s) => _d(s.date)).toSet();
    final today = _d(now);

    DateTime cursor;
    if (days.contains(today)) {
      cursor = today;
    } else if (days.contains(today.subtract(const Duration(days: 1)))) {
      cursor = today.subtract(const Duration(days: 1));
    } else {
      return 0;
    }

    var count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  /// 過去最長の連続日数。
  static int longestStreak(List<WorkoutSession> sessions) {
    if (sessions.isEmpty) return 0;
    final days = sessions.map((s) => _d(s.date)).toSet().toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final diff = days[i].difference(days[i - 1]).inDays;
      if (diff == 1) {
        run++;
        best = math.max(best, run);
      } else if (diff > 1) {
        run = 1;
      }
    }
    return best;
  }

  /// 今週（月曜始まり）の実施日数。
  static int sessionsThisWeek(List<WorkoutSession> sessions, DateTime now) {
    final today = _d(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return sessions
        .map((s) => _d(s.date))
        .toSet()
        .where((d) => !d.isBefore(monday) && !d.isAfter(today))
        .length;
  }

  /// 今週の各曜日を実施したか（月〜日の7要素）。
  static List<bool> weekPattern(List<WorkoutSession> sessions, DateTime now) {
    final today = _d(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final days = sessions.map((s) => _d(s.date)).toSet();
    return List.generate(
      7,
      (i) => days.contains(monday.add(Duration(days: i))),
    );
  }
}
