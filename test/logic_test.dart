import 'package:flutter_test/flutter_test.dart';
import 'package:gymgo/logic.dart';
import 'package:gymgo/models.dart';

void main() {
  group('適正負荷の計算', () {
    test('旧 GYMGO 資料の計算例と一致する（20kg×15回 → MAX28kg → 8回なら22kg）', () {
      final oneRm = LoadCalculator.estimateOneRm(20, 15);
      expect(oneRm, 28);

      final w = LoadCalculator.weightForReps(oneRm, 8);
      expect(w, 22);
    });

    test('1回の重量はそのまま推定MAXになる', () {
      expect(LoadCalculator.estimateOneRm(100, 1), 100);
    });

    test('表にない回数は前後の値から補間される（11回は12回と10回の間）', () {
      final p11 = LoadCalculator.percentForReps(11);
      expect(p11, lessThan(LoadCalculator.percentForReps(10)));
      expect(p11, greaterThan(LoadCalculator.percentForReps(12)));
    });

    test('回数が増えるほどパーセンテージは下がる（単調減少）', () {
      var prev = 101.0;
      for (var r = 1; r <= 20; r++) {
        final p = LoadCalculator.percentForReps(r);
        expect(p, lessThan(prev), reason: '$r回で単調性が崩れている');
        prev = p;
      }
    });

    test('目的別の推奨重量：筋肥大は10回、ダイエットは15回が基準', () {
      const oneRm = 100.0;
      expect(
        LoadCalculator.recommendedWeight(oneRm, Goal.hypertrophy),
        LoadCalculator.weightForReps(oneRm, 10),
      );
      expect(
        LoadCalculator.recommendedWeight(oneRm, Goal.diet),
        LoadCalculator.weightForReps(oneRm, 15),
      );
    });

    test('入力が0や負でも落ちない', () {
      expect(LoadCalculator.estimateOneRm(0, 10), 0);
      expect(LoadCalculator.estimateOneRm(-5, 10), 0);
      expect(LoadCalculator.weightForReps(0, 10), 0);
    });
  });

  group('継続の集計', () {
    WorkoutSession s(DateTime d) => WorkoutSession(
      date: d,
      goal: Goal.hypertrophy,
      plannedExerciseIds: const ['bench_press'],
      logs: const [],
    );

    test('今日やっていなくても、昨日までの連続は保持される', () {
      final now = DateTime(2026, 8, 1, 12);
      final sessions = [
        s(DateTime(2026, 7, 29)),
        s(DateTime(2026, 7, 30)),
        s(DateTime(2026, 7, 31)),
      ];
      expect(StreakCalculator.currentStreak(sessions, now), 3);
    });

    test('2日以上空くと連続は0になる', () {
      final now = DateTime(2026, 8, 1, 12);
      final sessions = [s(DateTime(2026, 7, 28))];
      expect(StreakCalculator.currentStreak(sessions, now), 0);
    });

    test('最長連続日数を正しく求める', () {
      final sessions = [
        s(DateTime(2026, 7, 1)),
        s(DateTime(2026, 7, 2)),
        s(DateTime(2026, 7, 3)),
        s(DateTime(2026, 7, 4)),
        s(DateTime(2026, 7, 10)),
      ];
      expect(StreakCalculator.longestStreak(sessions), 4);
    });
  });
}
