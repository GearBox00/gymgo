import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../format.dart';
import '../logic.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'workout.dart';

/// メニュー画面。
/// 旧 GYMGO の「目的別 → 部位別」構成を継承しつつ、
/// すべての種目カードに推奨重量を併記して、負荷計算が全画面に染み出す形にしている。
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final templates = MenuTemplate.forGoal(state.goal);
    final todayId = state.todayTemplate.title;

    return HexBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'MENU',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: GgColors.textPrimary,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    '${state.goal.label}向けのメニュー',
                    style: GgText.label,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...templates.map(
              (t) => _templateCard(context, state, t, t.title == todayId),
            ),
            const SizedBox(height: 8),
            const SectionLabel('ALL EXERCISES', ja: '部位別のすべての種目'),
            ..._groupsFor(state.goal).map((g) => _groupCard(context, state, g)),
          ],
        ),
      ),
    );
  }

  List<MuscleGroup> _groupsFor(Goal goal) => goal == Goal.hypertrophy
      ? MuscleGroup.values
      : [MuscleGroup.chest, MuscleGroup.back, MuscleGroup.legs, MuscleGroup.cardio];

  Widget _templateCard(
    BuildContext context,
    AppState state,
    MenuTemplate t,
    bool isToday,
  ) {
    return GgCard(
      margin: const EdgeInsets.only(bottom: 12),
      borderColor: isToday ? GgColors.neon.withValues(alpha: 0.55) : GgColors.line,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                t.title,
                style: GgText.label.copyWith(
                  fontSize: 12,
                  color: isToday ? GgColors.neonBright : GgColors.textFaint,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                t.subtitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: GgColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (isToday)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: GgColors.neon.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '今日',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: GgColors.neonBright,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...t.exerciseIds.map((id) {
            final ex = ExerciseMaster.byId(id);
            return _exerciseRow(context, state, ex);
          }),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => WorkoutScreen(template: t)),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 17),
              label: const Text('このメニューを開始'),
              style: TextButton.styleFrom(
                foregroundColor: isToday
                    ? GgColors.neonBright
                    : GgColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupCard(BuildContext context, AppState state, MuscleGroup g) {
    final exs = ExerciseMaster.byGroup(g);
    if (exs.isEmpty) return const SizedBox.shrink();

    return GgCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                g.labelEn,
                style: GgText.label.copyWith(color: GgColors.neonBright),
              ),
              const SizedBox(width: 8),
              Text(
                g.label,
                style: const TextStyle(
                  fontSize: 12,
                  color: GgColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...exs.map((ex) => _exerciseRow(context, state, ex)),
        ],
      ),
    );
  }

  Widget _exerciseRow(BuildContext context, AppState state, Exercise ex) {
    final w = state.recommendedWeight(ex.id);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _openDetail(context, state, ex),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            PriorityChip(ex.priority.mark, color: ex.priority.color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                ex.name,
                style: const TextStyle(
                  fontSize: 13,
                  color: GgColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (ex.usesWeight)
              Text(
                '${fmtKg(w)}kg',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: GgColors.neonBright,
                ),
              )
            else
              Text(
                '自重',
                style: GgText.label.copyWith(fontSize: 10),
              ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: GgColors.textFaint,
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, AppState state, Exercise ex) {
    final oneRm = state.currentOneRm(ex.id);
    final (heavy, light) = LoadCalculator.rangeWeights(oneRm, state.goal);

    showModalBottomSheet(
      context: context,
      backgroundColor: GgColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: GgColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  PriorityChip(ex.priority.mark, color: ex.priority.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ex.name,
                      style: GgText.title.copyWith(fontSize: 19),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${ex.nameEn} / ${ex.group.label} / ${ex.priority.label}',
                style: GgText.label,
              ),
              const SizedBox(height: 16),

              // 動画の差し替え枠（本開発ではフォーム解説動画を入れる想定）
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  decoration: BoxDecoration(
                    color: GgColors.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: GgColors.line),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_circle_outline_rounded,
                        size: 36,
                        color: GgColors.textFaint,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'フォーム解説動画（差し替え枠）',
                        style: TextStyle(
                          fontSize: 11,
                          color: GgColors.textFaint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(ex.description, style: GgText.body),
              const SizedBox(height: 18),

              if (ex.usesWeight) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: GgColors.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: GgColors.neon.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'あなたの適正負荷',
                        style: GgText.label.copyWith(
                          color: GgColors.neonBright,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${fmtKg(light)}〜${fmtKg(heavy)}',
                            style: GgText.stat.copyWith(
                              fontSize: 30,
                              color: GgColors.neonBright,
                            ),
                          ),
                          const Text(
                            ' kg',
                            style: TextStyle(
                              fontSize: 13,
                              color: GgColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${state.goal.label}\n${state.goal.repRangeLabel}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: GgColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '推定MAX ${fmtKg(oneRm)}kg から算出　'
                        '推奨 ${ex.defaultSets}セット',
                        style: const TextStyle(
                          fontSize: 11,
                          color: GgColors.textFaint,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],

              Text('FORM POINT', style: GgText.label),
              const SizedBox(height: 8),
              ...ex.formTips.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6, right: 8),
                        child: SizedBox(
                          width: 4,
                          height: 4,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: GgColors.neon,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: Text(t, style: GgText.body)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
