import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 初回起動時の目的選択。
/// ここで選んだ目的が、目標回数・適正負荷の%・インターバル秒数のすべてを決める。
class GoalSelectScreen extends StatefulWidget {
  const GoalSelectScreen({super.key});

  @override
  State<GoalSelectScreen> createState() => _GoalSelectScreenState();
}

class _GoalSelectScreenState extends State<GoalSelectScreen> {
  Goal? _selected;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Scaffold(
      body: HexBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(flex: 2),
                const Text(
                  'GYMGO',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: GgColors.textPrimary,
                    letterSpacing: 6,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 14),
                Container(width: 42, height: 3, color: GgColors.neon),
                const SizedBox(height: 18),
                const Text(
                  '「ちょうどいい重さ」が、\n続ける理由になる。',
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.6,
                    fontWeight: FontWeight.w700,
                    color: GgColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'あなたの記録から適正な重量を計算し、\n毎回「今日やること」を用意します。',
                  style: GgText.body,
                ),
                const Spacer(),
                const SectionLabel('SELECT YOUR GOAL', ja: '目的を選ぶ'),
                _goalCard(
                  Goal.hypertrophy,
                  icon: Icons.fitness_center_rounded,
                  headline: '筋肉を大きくしたい',
                  detail: '8〜12回 挙げられる重量で追い込みます。\nインターバルは90秒。',
                ),
                const SizedBox(height: 12),
                _goalCard(
                  Goal.diet,
                  icon: Icons.local_fire_department_rounded,
                  headline: '引き締めたい・痩せたい',
                  detail: '15〜20回 続けられる重量で回数を稼ぎます。\nインターバルは60秒。',
                ),
                const Spacer(),
                NeonButton(
                  label: 'はじめる',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _selected == null
                      ? null
                      : () => state.completeOnboarding(_selected!),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    '目的は後からいつでも変更できます',
                    style: TextStyle(fontSize: 11, color: GgColors.textFaint),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _goalCard(
    Goal goal, {
    required IconData icon,
    required String headline,
    required String detail,
  }) {
    final active = _selected == goal;
    return GgCard(
      onTap: () => setState(() => _selected = goal),
      borderColor: active ? GgColors.neon : GgColors.line,
      glowColor: active ? GgColors.neon : null,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: active
                  ? GgColors.neon.withValues(alpha: 0.18)
                  : GgColors.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: active ? GgColors.neonBright : GgColors.textSecondary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      goal.label,
                      style: GgText.title.copyWith(
                        color: active
                            ? GgColors.neonBright
                            : GgColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(goal.repRangeLabel, style: GgText.label),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  headline,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: GgColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(detail, style: GgText.body.copyWith(fontSize: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
