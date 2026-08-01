import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../format.dart';
import '../logic.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

/// 完了画面。
///
/// ここで「次回の推奨重量がこう変わります」まで見せるのが要点。
/// 終わった瞬間に、次に来る理由を作る。
class CompleteScreen extends StatefulWidget {
  const CompleteScreen({super.key, required this.result});
  final WorkoutResult result;

  @override
  State<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends State<CompleteScreen> {
  final _memoController = TextEditingController();

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final session = widget.result.session;
    final rate = session.achievementRate;
    final (volValue, volUnit) = fmtVolume(session.volume);

    return Scaffold(
      body: HexBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
                  children: [
                    _hero(rate),
                    const SizedBox(height: 24),
                    _summary(session, volValue, volUnit),
                    const SizedBox(height: 22),
                    if (widget.result.oneRmChanges.isNotEmpty) ...[
                      const SectionLabel('STRENGTH UPDATED', ja: '推定MAXの更新'),
                      _oneRmChanges(state),
                      const SizedBox(height: 22),
                    ],
                    if (widget.result.newBadgeIds.isNotEmpty) ...[
                      const SectionLabel('NEW BADGE', ja: 'バッジ獲得'),
                      _badges(),
                      const SizedBox(height: 22),
                    ],
                    const SectionLabel('MEMO', ja: '今日の振り返り（任意）'),
                    _memo(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: NeonButton(
                  label: 'ホームに戻る',
                  onPressed: () {
                    final text = _memoController.text.trim();
                    if (text.isNotEmpty) {
                      state.updateSessionMemo(session, text);
                    }
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(double rate) {
    return Column(
      children: [
        Text(
          'WORKOUT COMPLETE',
          style: GgText.label.copyWith(
            fontSize: 12,
            color: GgColors.success,
          ),
        ),
        const SizedBox(height: 18),
        ProgressRing(
          value: rate,
          size: 168,
          strokeWidth: 12,
          color: GgColors.success,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(rate * 100).round()}',
                style: GgText.stat.copyWith(
                  fontSize: 54,
                  color: GgColors.success,
                ),
              ),
              const Text(
                '% 達成',
                style: TextStyle(fontSize: 12, color: GgColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'おつかれさまでした',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: GgColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _summary(WorkoutSession session, String volValue, String volUnit) {
    return GgCard(
      child: Row(
        children: [
          Expanded(
            child: StatBlock(
              caption: 'MENU',
              value: '${session.logs.length}/${session.plannedExerciseIds.length}',
              unit: '種目',
            ),
          ),
          Container(width: 1, height: 40, color: GgColors.line),
          const SizedBox(width: 14),
          Expanded(
            child: StatBlock(
              caption: 'SETS',
              value: '${session.totalSets}',
              unit: 'セット',
            ),
          ),
          Container(width: 1, height: 40, color: GgColors.line),
          const SizedBox(width: 14),
          Expanded(
            child: StatBlock(
              caption: 'VOLUME',
              value: volValue,
              unit: volUnit,
              color: GgColors.neonBright,
            ),
          ),
        ],
      ),
    );
  }

  /// 「次回の推奨重量がこう変わるか」まで出す。これが次に来る理由になる。
  Widget _oneRmChanges(AppState state) {
    return Column(
      children: widget.result.oneRmChanges.entries.map((e) {
        final ex = ExerciseMaster.byId(e.key);
        final (before, after) = e.value;
        final nextWeight = LoadCalculator.recommendedWeight(after, state.goal);
        final prevWeight = LoadCalculator.recommendedWeight(before, state.goal);

        return GgCard(
          margin: const EdgeInsets.only(bottom: 10),
          borderColor: GgColors.success.withValues(alpha: 0.5),
          glowColor: GgColors.success,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.trending_up_rounded,
                    size: 17,
                    color: GgColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ex.name,
                      style: GgText.title.copyWith(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('推定MAX', style: GgText.label),
                  const SizedBox(width: 10),
                  Text(
                    '${fmtKg(before)}kg',
                    style: const TextStyle(
                      fontSize: 15,
                      color: GgColors.textFaint,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: GgColors.textFaint,
                    ),
                  ),
                  Text(
                    '${fmtKg(after)}kg',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: GgColors.success,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: GgColors.success.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '+${fmtKg(after - before)}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: GgColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: GgColors.surfaceAlt.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_repeat_rounded,
                      size: 14,
                      color: GgColors.neonBright,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: GgColors.textSecondary,
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(text: '次回の推奨重量　'),
                            TextSpan(
                              text: '${fmtKg(prevWeight)}kg → ',
                              style: const TextStyle(color: GgColors.textFaint),
                            ),
                            TextSpan(
                              text: '${fmtKg(nextWeight)}kg',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: GgColors.neonBright,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _badges() {
    return Column(
      children: widget.result.newBadgeIds.map((id) {
        final b = BadgeMaster.byId(id);
        return GgCard(
          margin: const EdgeInsets.only(bottom: 10),
          borderColor: b.color.withValues(alpha: 0.5),
          glowColor: b.color,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: b.color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(b.icon, color: b.color, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.name, style: GgText.title.copyWith(fontSize: 15)),
                    const SizedBox(height: 3),
                    Text(b.description, style: GgText.body.copyWith(fontSize: 11.5)),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _memo() {
    return GgCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: TextField(
        controller: _memoController,
        maxLines: 3,
        style: const TextStyle(fontSize: 13, color: GgColors.textPrimary),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: '調子・気づいたことなど（カレンダーから見返せます）',
          hintStyle: TextStyle(fontSize: 12, color: GgColors.textFaint),
        ),
      ),
    );
  }
}
