import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../format.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'workout.dart';

/// ホーム。
///
/// 旧 GYMGO のホームは「メニュー／負荷設定／カレンダー／お問い合わせ」の
/// ボタンが並ぶだけの入口だった。
/// 今回は **「今日は何を、何kgで」** を開いた瞬間に提示する画面に作り替えている。
/// 継続の最大の壁は「始めるまで」なので、考える余地をなくすのが狙い。
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});

  /// 下タブへの移動（0:ホーム 1:メニュー 2:STRENGTH 3:履歴 4:マイページ）
  final void Function(int index) onNavigate;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final template = state.todayTemplate;
    final done = state.doneToday;
    final now = DateTime.now();

    return HexBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _header(state),
            const SizedBox(height: 18),
            _todayCard(context, state, template, done),
            const SizedBox(height: 22),
            const SectionLabel('CONTINUITY', ja: '継続状況'),
            _continuityCard(state, now),
            const SizedBox(height: 22),
            const SectionLabel('RECENT GROWTH', ja: '最近の伸び'),
            _growthCard(context, state),
            const SizedBox(height: 22),
            _shortcuts(context),
          ],
        ),
      ),
    );
  }

  Widget _header(AppState state) {
    return Row(
      children: [
        const Text(
          'GYMGO',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: GgColors.textPrimary,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: GgColors.neon.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: GgColors.neon.withValues(alpha: 0.4)),
          ),
          child: Text(
            state.goal.label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: GgColors.neonBright,
            ),
          ),
        ),
      ],
    );
  }

  /// 今日のメニュー。推奨重量まで出しきることで、迷う時間をゼロにする。
  Widget _todayCard(
    BuildContext context,
    AppState state,
    MenuTemplate template,
    bool done,
  ) {
    return GgCard(
      borderColor: done ? GgColors.line : GgColors.neon.withValues(alpha: 0.55),
      glowColor: done ? null : GgColors.neon,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                done ? 'TODAY — COMPLETED' : "TODAY'S MENU",
                style: GgText.label.copyWith(
                  color: done ? GgColors.success : GgColors.neonBright,
                ),
              ),
              const Spacer(),
              if (done)
                const Icon(
                  Icons.check_circle_rounded,
                  color: GgColors.success,
                  size: 18,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                template.subtitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: GgColors.textPrimary,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(template.title, style: GgText.label),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...template.exerciseIds.map((id) {
            final ex = ExerciseMaster.byId(id);
            final w = state.recommendedWeight(id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  PriorityChip(ex.priority.mark, color: ex.priority.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ex.name,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: GgColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (ex.usesWeight)
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: fmtKg(w),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: GgColors.neonBright,
                            ),
                          ),
                          const TextSpan(
                            text: 'kg',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: GgColors.textSecondary,
                            ),
                          ),
                          TextSpan(
                            text: '  ×${state.goal.targetReps}回'
                                '×${ex.defaultSets}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: GgColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      '${state.goal.targetReps + 5}回×${ex.defaultSets}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: GgColors.textSecondary,
                      ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: GgColors.surfaceAlt.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calculate_rounded,
                  size: 14,
                  color: GgColors.textFaint,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'あなたの推定MAXから、${state.goal.label}に最適な重量を計算しています',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: GgColors.textFaint,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (done)
            Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 16,
                  color: GgColors.success,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '今日はもう完了しています。おつかれさまでした。',
                    style: TextStyle(fontSize: 12, color: GgColors.success),
                  ),
                ),
                TextButton(
                  onPressed: () => _startWorkout(context, template),
                  child: const Text('もう1回'),
                ),
              ],
            )
          else
            NeonButton(
              label: 'トレーニングを開始',
              icon: Icons.play_arrow_rounded,
              onPressed: () => _startWorkout(context, template),
            ),
        ],
      ),
    );
  }

  void _startWorkout(BuildContext context, MenuTemplate template) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WorkoutScreen(template: template)),
    );
  }

  Widget _continuityCard(AppState state, DateTime now) {
    final ratio = state.weeklyGoal == 0
        ? 0.0
        : state.weeklyDone / state.weeklyGoal;

    return GgCard(
      child: Column(
        children: [
          Row(
            children: [
              // 連続記録は、継続を支える一番強い数字なので最も大きく出す
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          size: 15,
                          color: GgColors.gold,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'STREAK',
                          style: GgText.label.copyWith(color: GgColors.gold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${state.streak}',
                          style: GgText.stat.copyWith(color: GgColors.gold),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '日連続',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: GgColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '自己最長 ${state.longestStreak}日',
                      style: const TextStyle(
                        fontSize: 11,
                        color: GgColors.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
              ProgressRing(
                value: ratio,
                size: 88,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${state.weeklyDone}',
                      style: GgText.statSmall.copyWith(
                        color: GgColors.neonBright,
                      ),
                    ),
                    Text(
                      '/ ${state.weeklyGoal}回',
                      style: const TextStyle(
                        fontSize: 10,
                        color: GgColors.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: GgColors.line, height: 1),
          const SizedBox(height: 14),
          WeekDots(pattern: state.weekPattern, todayIndex: now.weekday - 1),
        ],
      ),
    );
  }

  /// 「体重や見た目より先に推定MAXが伸びる」ことを見せる。
  Widget _growthCard(BuildContext context, AppState state) {
    final recent = [...state.oneRmRecords]
      ..sort((a, b) => b.date.compareTo(a.date));
    final shown = recent.take(3).toList();

    if (shown.isEmpty) {
      return const GgCard(
        child: Text('トレーニングを記録すると、ここに成長が表示されます', style: GgText.body),
      );
    }

    return GgCard(
      onTap: () => onNavigate(2),
      child: Column(
        children: [
          ...shown.map((r) {
            final ex = ExerciseMaster.byId(r.exerciseId);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.trending_up_rounded,
                    size: 15,
                    color: GgColors.success,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      ex.name,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: GgColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '推定MAX ',
                    style: GgText.label.copyWith(fontSize: 9.5),
                  ),
                  Text(
                    '${fmtKg(r.kg)}kg',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: GgColors.success,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('STRENGTH を見る', style: GgText.label),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 15,
                color: GgColors.textFaint,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shortcuts(BuildContext context) {
    Widget item(IconData icon, String label, int index) => Expanded(
      child: GgCard(
        onTap: () => onNavigate(index),
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, size: 20, color: GgColors.neonBright),
            const SizedBox(height: 7),
            Text(
              label,
              style: const TextStyle(fontSize: 10.5, color: GgColors.textSecondary),
            ),
          ],
        ),
      ),
    );

    return Row(
      children: [
        item(Icons.list_alt_rounded, 'メニュー', 1),
        const SizedBox(width: 10),
        item(Icons.hexagon_outlined, 'STRENGTH', 2),
        const SizedBox(width: 10),
        item(Icons.calendar_month_rounded, '履歴', 3),
      ],
    );
  }
}
