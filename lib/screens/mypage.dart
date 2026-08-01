import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../format.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// マイページ。累計statsとバッジ、設定。
/// 未獲得バッジをシルエットで見せることで「集めたい」を作る。
class MyPageScreen extends StatelessWidget {
  const MyPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final (vol, unit) = fmtVolume(state.totalVolume);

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
                  'MY PAGE',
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
                  child: Text('あなたの記録', style: GgText.label),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _stats(state, vol, unit),
            const SizedBox(height: 22),
            SectionLabel(
              'BADGES',
              ja: 'バッジ',
              trailing: Text(
                '${state.unlockedBadgeIds.length} / ${BadgeMaster.all.length}',
                style: GgText.label,
              ),
            ),
            _badgeGrid(state),
            const SizedBox(height: 22),
            const SectionLabel('SETTINGS', ja: '設定'),
            _settings(context, state),
            const SizedBox(height: 24),
            _sampleNotice(),
          ],
        ),
      ),
    );
  }

  Widget _stats(AppState state, String vol, String unit) {
    return Column(
      children: [
        GgCard(
          child: Row(
            children: [
              Expanded(
                child: StatBlock(
                  caption: 'TOTAL VOLUME',
                  value: vol,
                  unit: unit,
                  color: GgColors.neonBright,
                  big: true,
                ),
              ),
              Expanded(
                child: StatBlock(
                  caption: 'WORKOUTS',
                  value: '${state.totalSessions}',
                  unit: '回',
                  big: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GgCard(
          child: Row(
            children: [
              Expanded(
                child: StatBlock(
                  caption: 'LONGEST STREAK',
                  value: '${state.longestStreak}',
                  unit: '日',
                  color: GgColors.gold,
                ),
              ),
              Expanded(
                child: StatBlock(
                  caption: 'MAX UPDATES',
                  value: '${state.recordUpdateCount}',
                  unit: '回',
                  color: GgColors.success,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _badgeGrid(AppState state) {
    return GgCard(
      child: Wrap(
        spacing: 10,
        runSpacing: 14,
        children: BadgeMaster.all.map((b) {
          final unlocked = state.unlockedBadgeIds.contains(b.id);
          return SizedBox(
            width: 76,
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? b.color.withValues(alpha: 0.16)
                        : GgColors.surfaceAlt,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: unlocked
                          ? b.color.withValues(alpha: 0.55)
                          : GgColors.line,
                    ),
                    boxShadow:
                        unlocked ? neonGlow(b.color, strength: 0.25) : null,
                  ),
                  child: Icon(
                    unlocked ? b.icon : Icons.lock_outline_rounded,
                    size: 24,
                    color: unlocked
                        ? b.color
                        : GgColors.textFaint.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  b.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.3,
                    fontWeight: unlocked ? FontWeight.w700 : FontWeight.w400,
                    color: unlocked
                        ? GgColors.textPrimary
                        : GgColors.textFaint,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  b.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 8.5,
                    height: 1.3,
                    color: GgColors.textFaint,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _settings(BuildContext context, AppState state) {
    return GgCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          _settingRow(
            icon: Icons.flag_rounded,
            label: 'トレーニングの目的',
            value: '${state.goal.label}（${state.goal.repRangeLabel}）',
            onTap: () => _selectGoal(context, state),
          ),
          const Divider(color: GgColors.line, height: 1),
          _settingRow(
            icon: Icons.timer_outlined,
            label: 'インターバル',
            value: '${state.intervalSeconds}秒',
            onTap: () => _selectInterval(context, state),
          ),
          const Divider(color: GgColors.line, height: 1),
          _settingRow(
            icon: Icons.calendar_view_week_rounded,
            label: '週の目標回数',
            value: '週${state.weeklyGoal}回',
            onTap: () => _selectWeeklyGoal(context, state),
          ),
          const Divider(color: GgColors.line, height: 1),
          _settingRow(
            icon: Icons.restart_alt_rounded,
            label: 'デモのデータを初期状態に戻す',
            value: '',
            onTap: () => _confirmReset(context, state),
          ),
        ],
      ),
    );
  }

  Widget _settingRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 17, color: GgColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: GgColors.textPrimary,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: GgColors.neonBright,
                fontWeight: FontWeight.w700,
              ),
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

  void _selectGoal(BuildContext context, AppState state) {
    _showOptions<Goal>(
      context,
      title: 'トレーニングの目的',
      note: '目的を変えると、目標回数・適正負荷・インターバルがすべて切り替わります。',
      options: Goal.values,
      current: state.goal,
      labelOf: (g) => '${g.label}（${g.repRangeLabel}）',
      onSelect: state.setGoal,
    );
  }

  void _selectInterval(BuildContext context, AppState state) {
    _showOptions<int>(
      context,
      title: 'インターバル',
      note: 'ダイエットは60秒、筋肥大は60〜90秒が目安です。',
      options: const [45, 60, 90, 120],
      current: state.intervalSeconds,
      labelOf: (v) => '$v秒',
      onSelect: state.setIntervalSeconds,
    );
  }

  void _selectWeeklyGoal(BuildContext context, AppState state) {
    _showOptions<int>(
      context,
      title: '週の目標回数',
      note: 'ホームの達成リングの分母になります。',
      options: const [2, 3, 4, 5, 6],
      current: state.weeklyGoal,
      labelOf: (v) => '週$v回',
      onSelect: state.setWeeklyGoal,
    );
  }

  void _showOptions<T>(
    BuildContext context, {
    required String title,
    required String note,
    required List<T> options,
    required T current,
    required String Function(T) labelOf,
    required void Function(T) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: GgColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GgText.title),
            const SizedBox(height: 6),
            Text(note, style: GgText.body),
            const SizedBox(height: 14),
            ...options.map((o) {
              final selected = o == current;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  labelOf(o),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
                    color: selected
                        ? GgColors.neonBright
                        : GgColors.textPrimary,
                  ),
                ),
                trailing: selected
                    ? const Icon(
                        Icons.check_rounded,
                        color: GgColors.neonBright,
                        size: 18,
                      )
                    : null,
                onTap: () {
                  onSelect(o);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GgColors.surface,
        title: const Text('デモデータを初期化しますか？', style: GgText.title),
        content: const Text(
          'このデモで記録した内容が消え、最初のサンプルデータに戻ります。',
          style: GgText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              '初期化する',
              style: TextStyle(color: GgColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await state.resetToSeed();
  }

  Widget _sampleNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GgColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GgColors.line),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: GgColors.textFaint),
              SizedBox(width: 7),
              Text(
                'これは提案用のサンプルアプリです',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: GgColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '過去に制作した筋トレアプリをベースに、設計とデザインを作り直した試作です。'
            '表示されている記録はすべてサンプルデータで、データは端末内にのみ保存されます。'
            'サーバー連携・ログイン・通知は、この試作には含まれていません。',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.6,
              color: GgColors.textFaint,
            ),
          ),
        ],
      ),
    );
  }
}
