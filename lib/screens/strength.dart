import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../format.dart';
import '../logic.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

/// STRENGTH 画面。旧 GYMGO の「負荷設定」を発展させた、このアプリの主役。
///
/// 適正負荷の計算を、単なる電卓ではなく「成長を見せる場所」として作っている。
/// 体重や見た目より先に動くのが推定MAXなので、ここが一番早く手に入る達成感になる。
class StrengthScreen extends StatelessWidget {
  const StrengthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final radarGroups =
        MuscleGroup.values.where((g) => g.inRadar).toList();
    final monthAgo = DateTime.now().subtract(const Duration(days: 30));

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
                  'STRENGTH',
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
                  child: Text('パワーステータス', style: GgText.label),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _radarCard(state, radarGroups, monthAgo),
            const SizedBox(height: 22),
            SectionLabel(
              'ESTIMATED MAX',
              ja: '種目別の推定MAX',
              trailing: TextButton.icon(
                onPressed: () => _openMeasureSheet(context, state),
                icon: const Icon(Icons.straighten_rounded, size: 15),
                label: const Text('測定する', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: GgColors.neonBright,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            ...radarGroups.map((g) => _groupSection(context, state, g)),
            const SizedBox(height: 12),
            _formulaCard(state),
          ],
        ),
      ),
    );
  }

  Widget _radarCard(
    AppState state,
    List<MuscleGroup> groups,
    DateTime monthAgo,
  ) {
    final current = groups.map((g) => state.groupStrength(g)).toList();
    final previous =
        groups.map((g) => state.groupStrength(g, at: monthAgo)).toList();

    final curSum = current.fold(0.0, (a, b) => a + b);
    final prevSum = previous.fold(0.0, (a, b) => a + b);
    final growth = prevSum <= 0 ? 0.0 : (curSum - prevSum) / prevSum * 100;

    return GgCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        children: [
          Center(
            child: StrengthRadar(
              labels: groups.map((g) => g.label).toList(),
              values: current,
              previousValues: previous,
              size: 250,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend(GgColors.neonBright, '現在'),
              const SizedBox(width: 18),
              _legend(GgColors.textFaint, '30日前'),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: GgColors.success.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: GgColors.success.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'この30日の成長',
                  style: GgText.label.copyWith(color: GgColors.success),
                ),
                const SizedBox(height: 6),
                Text(
                  '+${growth.toStringAsFixed(1)}%',
                  style: GgText.stat.copyWith(
                    fontSize: 32,
                    color: GgColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color c, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 16,
        height: 3,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 11, color: GgColors.textFaint)),
    ],
  );

  Widget _groupSection(
    BuildContext context,
    AppState state,
    MuscleGroup group,
  ) {
    final exs =
        ExerciseMaster.byGroup(group).where((e) => e.usesWeight).toList();
    if (exs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GgCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  group.labelEn,
                  style: GgText.label.copyWith(color: GgColors.neonBright),
                ),
                const SizedBox(width: 8),
                Text(
                  group.label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: GgColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...exs.map((ex) {
              final oneRm = state.currentOneRm(ex.id);
              final rec = LoadCalculator.recommendedWeight(oneRm, state.goal);
              final history = state.oneRmHistory(ex.id);
              final updated = history.isEmpty ? null : history.last.date;

              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _openExerciseDetail(context, state, ex),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ex.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: GgColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              updated == null
                                  ? '未測定'
                                  : '${fmtDate(updated)} 更新　'
                                      '推奨 ${fmtKg(rec)}kg',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: GgColors.textFaint,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                fmtKg(oneRm),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: GgColors.textPrimary,
                                ),
                              ),
                              const Text(
                                'kg',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: GgColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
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
            }),
          ],
        ),
      ),
    );
  }

  /// 計算方法をユーザーに開示する。「なぜこの重さなのか」が分かると納得して続けられる。
  Widget _formulaCard(AppState state) {
    return GgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calculate_rounded,
                size: 15,
                color: GgColors.neonBright,
              ),
              const SizedBox(width: 7),
              Text('HOW IT WORKS', style: GgText.label),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '「◯kgで◯回挙がった」という記録から、1回だけ挙げられる重さ（推定MAX）を'
            '逆算しています。そこに目的別のパーセンテージを掛けたものが、'
            'あなたにとっての適正負荷です。',
            style: GgText.body,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: GgColors.surfaceAlt.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('計算例', style: GgText.label),
                const SizedBox(height: 7),
                const Text(
                  '20kg で 15回 挙がった\n'
                  '　→ 15回のパーセンテージは 70%\n'
                  '　→ 20 ÷ 0.70 ＝ 推定MAX 28kg\n'
                  '　→ 8回設定なら 28 × 80% ＝ 22kg',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.7,
                    color: GgColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '現在の目的：${state.goal.label}（${state.goal.repRangeLabel}）',
            style: const TextStyle(fontSize: 11, color: GgColors.textFaint),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 種目の詳細（推移グラフ）
  // ─────────────────────────────────────────────

  void _openExerciseDetail(
    BuildContext context,
    AppState state,
    Exercise ex,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: GgColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        final history = state.oneRmHistory(ex.id);
        final points = history.map((r) => (r.date, r.kg)).toList();
        final oneRm = state.currentOneRm(ex.id);
        final (heavy, light) =
            LoadCalculator.rangeWeights(oneRm, state.goal);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
              Text(ex.name, style: GgText.title.copyWith(fontSize: 19)),
              const SizedBox(height: 3),
              Text('${ex.nameEn} / ${ex.group.label}', style: GgText.label),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: StatBlock(
                      caption: 'ESTIMATED MAX',
                      value: fmtKg(oneRm),
                      unit: 'kg',
                      color: GgColors.neonBright,
                      big: true,
                    ),
                  ),
                  Expanded(
                    child: StatBlock(
                      caption: '${state.goal.label}の適正',
                      value: '${fmtKg(light)}〜${fmtKg(heavy)}',
                      unit: 'kg',
                      color: GgColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('MAX の推移', style: GgText.label),
              const SizedBox(height: 8),
              OneRmLineChart(points: points),
              const SizedBox(height: 16),
              Text(ex.description, style: GgText.body),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────
  // 測定モード
  // ─────────────────────────────────────────────

  void _openMeasureSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: GgColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => _MeasureSheet(state: state),
    );
  }
}

/// 測定モード。旧 GYMGO の「負荷設定」機能そのもの。
class _MeasureSheet extends StatefulWidget {
  const _MeasureSheet({required this.state});
  final AppState state;

  @override
  State<_MeasureSheet> createState() => _MeasureSheetState();
}

class _MeasureSheetState extends State<_MeasureSheet> {
  late Exercise _exercise;
  double _weight = 20;
  int _reps = 15;

  @override
  void initState() {
    super.initState();
    _exercise = ExerciseMaster.all.firstWhere((e) => e.usesWeight);
    _weight = widget.state.currentOneRm(_exercise.id) * 0.7;
    _weight = (_weight / 2.5).round() * 2.5;
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.state.goal;
    final oneRm = LoadCalculator.estimateOneRm(_weight, _reps);
    final current = widget.state.currentOneRm(_exercise.id);
    final isRecord = oneRm > current;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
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
            const Text('適正負荷を測定する', style: GgText.title),
            const SizedBox(height: 6),
            const Text(
              '限界まで挙げられた重量と回数を入力してください。\n'
              'そこからあなたの推定MAXと適正な重量を計算します。',
              style: GgText.body,
            ),
            const SizedBox(height: 18),
            Text('種目', style: GgText.label),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: GgColors.surfaceAlt,
                borderRadius: BorderRadius.circular(11),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _exercise.id,
                  isExpanded: true,
                  dropdownColor: GgColors.surfaceAlt,
                  style: const TextStyle(
                    fontSize: 14,
                    color: GgColors.textPrimary,
                  ),
                  items: ExerciseMaster.all
                      .where((e) => e.usesWeight)
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.id,
                          child: Text('${e.group.label}　${e.name}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _exercise = ExerciseMaster.byId(v);
                      _weight =
                          ((widget.state.currentOneRm(v) * 0.7) / 2.5)
                              .round() *
                          2.5;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            _row(
              '扱えた重量',
              fmtKg(_weight),
              'kg',
              () => setState(() => _weight = (_weight - 2.5).clamp(0, 500)),
              () => setState(() => _weight = (_weight + 2.5).clamp(0, 500)),
            ),
            const SizedBox(height: 10),
            _row(
              '挙がった回数',
              '$_reps',
              '回',
              () => setState(() => _reps = (_reps - 1).clamp(1, 20)),
              () => setState(() => _reps = (_reps + 1).clamp(1, 20)),
            ),
            const SizedBox(height: 18),

            // 計算結果
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: GgColors.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isRecord ? GgColors.success : GgColors.line,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('RESULT', style: GgText.label),
                      const Spacer(),
                      Text(
                        '$_reps回 = MAXの'
                        '${LoadCalculator.percentForReps(_reps).round()}%',
                        style: GgText.label,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      const Text('推定MAX', style: GgText.body),
                      const SizedBox(width: 12),
                      Text(
                        fmtKg(oneRm),
                        style: GgText.stat.copyWith(
                          fontSize: 36,
                          color: isRecord
                              ? GgColors.success
                              : GgColors.neonBright,
                        ),
                      ),
                      const Text(
                        ' kg',
                        style: TextStyle(
                          fontSize: 13,
                          color: GgColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: GgColors.line, height: 1),
                  const SizedBox(height: 14),
                  Text(
                    '${goal.label}（${goal.repRangeLabel}）の適正負荷',
                    style: GgText.label.copyWith(color: GgColors.neonBright),
                  ),
                  const SizedBox(height: 10),
                  ..._repsToShow(goal).map(
                    (reps) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 52,
                              child: Text(
                                '$reps回',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: GgColors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: LinearProgressIndicator(
                                value:
                                    LoadCalculator.percentForReps(reps) / 100,
                                minHeight: 5,
                                backgroundColor: GgColors.surfaceAlt,
                                valueColor: const AlwaysStoppedAnimation(
                                  GgColors.neon,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${fmtKg(LoadCalculator.weightForReps(oneRm, reps))}kg',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: GgColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (isRecord)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 15,
                      color: GgColors.success,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '現在の推定MAX ${fmtKg(current)}kg を上回っています',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: GgColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            NeonButton(
              label: '推定MAXを更新する',
              icon: Icons.check_rounded,
              color: isRecord ? GgColors.success : GgColors.neon,
              onPressed: oneRm <= 0
                  ? null
                  : () {
                      widget.state.updateOneRm(_exercise.id, oneRm);
                      Navigator.pop(context);
                    },
            ),
          ],
        ),
      ),
    );
  }

  /// 適正負荷表に出す回数。目的のレンジの下限・中間・上限。
  List<int> _repsToShow(Goal goal) => [
    goal.minReps,
    ((goal.minReps + goal.maxReps) / 2).round(),
    goal.maxReps,
  ];

  Widget _row(
    String label,
    String value,
    String unit,
    VoidCallback minus,
    VoidCallback plus,
  ) {
    Widget btn(IconData icon, VoidCallback onTap) => Material(
      color: GgColors.surfaceAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 19, color: GgColors.textPrimary),
        ),
      ),
    );

    return Row(
      children: [
        Expanded(child: Text(label, style: GgText.body)),
        btn(Icons.remove_rounded, minus),
        SizedBox(
          width: 92,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: GgText.statSmall),
              const SizedBox(width: 2),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 11,
                  color: GgColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        btn(Icons.add_rounded, plus),
      ],
    );
  }
}
