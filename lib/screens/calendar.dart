import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../format.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

/// カレンダー / 履歴。
/// 旧 GYMGO のカレンダー＋メモ機能を継承しつつ、
/// 「使用重量」ではなく「推定MAXの伸び」をグラフに出すのが今回の変更点。
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month;
  DateTime? _selected;
  String _graphExerciseId = 'bench_press';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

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
                  'HISTORY',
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
                  child: Text('記録と推移', style: GgText.label),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _calendarCard(state),
            const SizedBox(height: 18),
            if (_selected != null) _dayDetail(state, _selected!),
            const SizedBox(height: 22),
            const SectionLabel('MAX PROGRESS', ja: '推定MAXの推移'),
            _graphCard(state),
          ],
        ),
      ),
    );
  }

  Widget _calendarCard(AppState state) {
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = first.weekday - 1; // 月曜始まり
    final today = DateTime.now();

    return GgCard(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                color: GgColors.textSecondary,
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1),
                ),
              ),
              Expanded(
                child: Text(
                  '${_month.year}年 ${_month.month}月',
                  textAlign: TextAlign.center,
                  style: GgText.title.copyWith(fontSize: 15),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                color: GgColors.textSecondary,
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: weekdayLabels
                .map(
                  (l) => Expanded(
                    child: Center(
                      child: Text(
                        l,
                        style: TextStyle(
                          fontSize: 10,
                          color: l == '日'
                              ? GgColors.danger.withValues(alpha: 0.7)
                              : GgColors.textFaint,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          ...List.generate(((leading + daysInMonth) / 7).ceil(), (row) {
            return Row(
              children: List.generate(7, (col) {
                final dayNum = row * 7 + col - leading + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 40));
                }
                final date = DateTime(_month.year, _month.month, dayNum);
                final has = state.sessionsOn(date).isNotEmpty;
                final isToday = date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;
                final isSelected = _selected != null &&
                    date.year == _selected!.year &&
                    date.month == _selected!.month &&
                    date.day == _selected!.day;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = date),
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: has
                            ? GgColors.neon.withValues(alpha: 0.22)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: isSelected
                            ? Border.all(color: GgColors.neonBright, width: 1.4)
                            : isToday
                                ? Border.all(
                                    color: GgColors.success.withValues(
                                      alpha: 0.6,
                                    ),
                                  )
                                : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  has ? FontWeight.w800 : FontWeight.w400,
                              color: has
                                  ? GgColors.textPrimary
                                  : GgColors.textFaint,
                            ),
                          ),
                          if (has)
                            Container(
                              margin: const EdgeInsets.only(top: 3),
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: GgColors.neonBright,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '今月 ${_sessionsInMonth(state).length} 回',
                style: GgText.label,
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<WorkoutSession> _sessionsInMonth(AppState state) => state.sessions
      .where(
        (s) => s.date.year == _month.year && s.date.month == _month.month,
      )
      .toList();

  Widget _dayDetail(AppState state, DateTime day) {
    final sessions = state.sessionsOn(day);

    if (sessions.isEmpty) {
      return GgCard(
        child: Row(
          children: [
            const Icon(
              Icons.event_busy_rounded,
              size: 16,
              color: GgColors.textFaint,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${fmtDateFull(day)} の記録はありません',
                style: GgText.body,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: sessions.map((s) {
        final (vol, unit) = fmtVolume(s.volume);
        return GgCard(
          margin: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(fmtDateFull(s.date), style: GgText.title.copyWith(fontSize: 14)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: GgColors.success.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '達成率 ${(s.achievementRate * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: GgColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${s.goal.label}　$vol$unit　${s.totalSets}セット',
                style: GgText.label,
              ),
              const SizedBox(height: 12),
              ...s.logs.map((l) {
                final ex = ExerciseMaster.byId(l.exerciseId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 116,
                        child: Text(
                          ex.name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: GgColors.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: l.sets
                              .map(
                                (st) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: GgColors.surfaceAlt,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    ex.usesWeight
                                        ? '${fmtKg(st.weightKg)}×${st.reps}'
                                        : '${st.reps}回',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: GgColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (s.memo.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: GgColors.surfaceAlt.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.sticky_note_2_outlined,
                        size: 13,
                        color: GgColors.textFaint,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.memo,
                          style: GgText.body.copyWith(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _graphCard(AppState state) {
    final weighted =
        ExerciseMaster.all.where((e) => e.usesWeight).toList();
    final history = state.oneRmHistory(_graphExerciseId);
    final points = history.map((r) => (r.date, r.kg)).toList();
    final ex = ExerciseMaster.byId(_graphExerciseId);

    return GgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: GgColors.surfaceAlt,
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _graphExerciseId,
                isExpanded: true,
                dropdownColor: GgColors.surfaceAlt,
                style: const TextStyle(
                  fontSize: 13,
                  color: GgColors.textPrimary,
                ),
                items: weighted
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text('${e.group.label}　${e.name}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) =>
                    setState(() => _graphExerciseId = v ?? _graphExerciseId),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('現在の推定MAX', style: GgText.label),
              const SizedBox(width: 10),
              Text(
                fmtKg(state.currentOneRm(ex.id)),
                style: GgText.statSmall.copyWith(color: GgColors.success),
              ),
              const Text(
                ' kg',
                style: TextStyle(fontSize: 11, color: GgColors.textSecondary),
              ),
              const Spacer(),
              if (points.length >= 2)
                Text(
                  '30日で +${fmtKg(points.last.$2 - points.first.$2)}kg',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: GgColors.success,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          OneRmLineChart(points: points),
          const SizedBox(height: 6),
          const Text(
            '使用重量ではなく「推定MAX」の伸びを表示しています。'
            '見た目や体重より先に動く数字なので、成長を一番早く実感できます。',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.5,
              color: GgColors.textFaint,
            ),
          ),
        ],
      ),
    );
  }
}
