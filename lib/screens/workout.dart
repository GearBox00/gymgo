import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';
import '../format.dart';
import '../logic.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'complete.dart';

/// ワークアウト実行画面。
///
/// ・入力の初期値は「推奨重量」。ユーザーはほぼ確認するだけで記録が終わる。
/// ・記録が推定MAXを超えた瞬間に RECORD UPDATE を出す。
///   後から気づくのでは報酬にならないので、その場で効かせるのが要点。
/// ・セット完了で、目的別のインターバルタイマーが自動で走り出す。
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, required this.template});
  final MenuTemplate template;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  int _exerciseIndex = 0;
  final Map<String, List<SetRecord>> _logs = {};

  double _weight = 0;
  int _reps = 10;

  /// 開始時点の推定MAX。これを超えたら RECORD UPDATE。
  final Map<String, double> _baseOneRm = {};
  final Map<String, double> _sessionBest = {};

  Timer? _timer;
  Timer? _recordTimer;
  int _remaining = 0;
  bool _resting = false;

  bool _showRecord = false;
  String _recordText = '';

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppScope.of(context);
    for (final id in widget.template.exerciseIds) {
      _baseOneRm[id] = state.currentOneRm(id);
    }
    _loadInputsFor(state, 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recordTimer?.cancel();
    super.dispose();
  }

  Exercise get _exercise =>
      ExerciseMaster.byId(widget.template.exerciseIds[_exerciseIndex]);

  List<SetRecord> get _currentSets => _logs[_exercise.id] ?? const [];

  void _loadInputsFor(AppState state, int index) {
    final ex = ExerciseMaster.byId(widget.template.exerciseIds[index]);
    _weight = ex.usesWeight ? state.recommendedWeight(ex.id) : 0;
    _reps = ex.usesWeight ? state.goal.targetReps : state.goal.targetReps + 5;
  }

  // ─────────────────────────────────────────────
  // セット記録
  // ─────────────────────────────────────────────

  void _completeSet() {
    final state = AppScope.of(context);
    final ex = _exercise;

    setState(() {
      _logs.putIfAbsent(ex.id, () => []);
      _logs[ex.id]!.add(SetRecord(weightKg: _weight, reps: _reps));
    });

    // 推定MAXを更新したか、その場で判定する
    if (ex.usesWeight) {
      final est = LoadCalculator.estimateOneRm(_weight, _reps);
      final best = _sessionBest[ex.id] ?? _baseOneRm[ex.id] ?? 0;
      if (est > best) {
        _sessionBest[ex.id] = est;
        _celebrateRecord(ex, est, _baseOneRm[ex.id] ?? 0);
      }
    }

    final isLastSet = _currentSets.length >= ex.defaultSets;
    if (isLastSet) {
      _goNextExercise(state);
    } else {
      _startRest(state.intervalSeconds);
    }
  }

  void _celebrateRecord(Exercise ex, double after, double before) {
    setState(() {
      _showRecord = true;
      _recordText = '${ex.name}  ${fmtKg(before)} → ${fmtKg(after)} kg';
    });
    _recordTimer?.cancel();
    _recordTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _showRecord = false);
    });
  }

  void _goNextExercise(AppState state) {
    if (_exerciseIndex >= widget.template.exerciseIds.length - 1) {
      _finish(state);
      return;
    }
    setState(() {
      _exerciseIndex++;
      _loadInputsFor(state, _exerciseIndex);
    });
    _startRest(state.intervalSeconds);
  }

  void _skipExercise(AppState state) {
    if (_exerciseIndex >= widget.template.exerciseIds.length - 1) {
      _finish(state);
      return;
    }
    setState(() {
      _exerciseIndex++;
      _loadInputsFor(state, _exerciseIndex);
    });
  }

  void _finish(AppState state) {
    _timer?.cancel();
    final logs = _logs.entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => ExerciseLog(exerciseId: e.key, sets: e.value))
        .toList();

    if (logs.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final result = state.completeWorkout(
      plannedIds: widget.template.exerciseIds,
      logs: logs,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => CompleteScreen(result: result)),
    );
  }

  // ─────────────────────────────────────────────
  // インターバルタイマー
  // ─────────────────────────────────────────────

  void _startRest(int seconds) {
    _timer?.cancel();
    setState(() {
      _resting = true;
      _remaining = seconds;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        setState(() => _resting = false);
      }
    });
  }

  void _skipRest() {
    _timer?.cancel();
    setState(() => _resting = false);
  }

  // ─────────────────────────────────────────────
  // 画面
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ex = _exercise;
    final totalSets = widget.template.exerciseIds
        .map((id) => ExerciseMaster.byId(id).defaultSets)
        .fold(0, (a, b) => a + b);
    final doneSets = _logs.values.fold(0, (a, b) => a + b.length);

    return Scaffold(
      body: HexBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _topBar(state, doneSets, totalSets),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _exerciseHeader(ex),
                          const SizedBox(height: 18),
                          _inputCard(state, ex),
                          const SizedBox(height: 16),
                          _setList(ex),
                          const SizedBox(height: 16),
                          _tips(ex),
                        ],
                      ),
                    ),
                  ),
                  _bottomBar(state, ex),
                ],
              ),
              if (_resting) _restOverlay(state),
              if (_showRecord) _recordOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppState state, int doneSets, int totalSets) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close_rounded),
                color: GgColors.textSecondary,
                onPressed: () => _confirmQuit(state),
              ),
              Expanded(
                child: Text(
                  widget.template.subtitle,
                  style: GgText.title.copyWith(fontSize: 15),
                ),
              ),
              Text(
                '$doneSets / $totalSets セット',
                style: GgText.label,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: totalSets == 0 ? 0 : doneSets / totalSets,
              minHeight: 4,
              backgroundColor: GgColors.surfaceAlt,
              valueColor: const AlwaysStoppedAnimation(GgColors.neonBright),
            ),
          ),
        ],
      ),
    );
  }

  Widget _exerciseHeader(Exercise ex) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PriorityChip(ex.priority.mark, color: ex.priority.color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ex.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: GgColors.textPrimary,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              Text('${ex.nameEn}  /  ${ex.group.label}', style: GgText.label),
            ],
          ),
        ),
      ],
    );
  }

  /// 入力欄。初期値は推奨重量なので、基本は「確認して押すだけ」で終わる。
  Widget _inputCard(AppState state, Exercise ex) {
    final setNo = _currentSets.length + 1;
    final last = state.lastUsedWeight(ex.id);

    return GgCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              Text('SET $setNo / ${ex.defaultSets}',
                  style: GgText.label.copyWith(color: GgColors.neonBright)),
              const Spacer(),
              if (ex.usesWeight && last != null)
                Text('前回 ${fmtKg(last)}kg', style: GgText.label),
            ],
          ),
          const SizedBox(height: 14),
          if (ex.usesWeight) ...[
            _stepper(
              label: '重量',
              value: fmtKg(_weight),
              unit: 'kg',
              onMinus: () => setState(
                () => _weight = (_weight - 2.5).clamp(0, 500),
              ),
              onPlus: () => setState(
                () => _weight = (_weight + 2.5).clamp(0, 500),
              ),
              highlight: true,
            ),
            const SizedBox(height: 10),
          ],
          _stepper(
            label: '回数',
            value: '$_reps',
            unit: '回',
            onMinus: () => setState(() => _reps = (_reps - 1).clamp(1, 100)),
            onPlus: () => setState(() => _reps = (_reps + 1).clamp(1, 100)),
          ),
          if (ex.usesWeight) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: GgColors.surfaceAlt.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded,
                      size: 14, color: GgColors.textFaint),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'この記録なら 推定MAX '
                      '${fmtKg(LoadCalculator.estimateOneRm(_weight, _reps))}kg',
                      style: const TextStyle(
                        fontSize: 11,
                        color: GgColors.textFaint,
                      ),
                    ),
                  ),
                  Text(
                    '現在 ${fmtKg(_sessionBest[ex.id] ?? _baseOneRm[ex.id] ?? 0)}kg',
                    style: const TextStyle(
                      fontSize: 11,
                      color: GgColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stepper({
    required String label,
    required String value,
    required String unit,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    bool highlight = false,
  }) {
    Widget btn(IconData icon, VoidCallback onTap) => Material(
      color: GgColors.surfaceAlt,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: GgColors.textPrimary, size: 20),
        ),
      ),
    );

    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(label, style: GgText.label),
        ),
        btn(Icons.remove_rounded, onMinus),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GgText.stat.copyWith(
                  fontSize: 34,
                  color: highlight ? GgColors.neonBright : GgColors.textPrimary,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: GgColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        btn(Icons.add_rounded, onPlus),
      ],
    );
  }

  Widget _setList(Exercise ex) {
    if (_currentSets.isEmpty) return const SizedBox.shrink();
    return GgCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('この種目の記録', style: GgText.label),
          const SizedBox(height: 8),
          ..._currentSets.asMap().entries.map((e) {
            final s = e.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 14, color: GgColors.success),
                  const SizedBox(width: 8),
                  Text('SET ${e.key + 1}', style: GgText.label),
                  const Spacer(),
                  Text(
                    ex.usesWeight
                        ? '${fmtKg(s.weightKg)}kg × ${s.reps}回'
                        : '${s.reps}回',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: GgColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _tips(Exercise ex) {
    return GgCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FORM POINT', style: GgText.label),
          const SizedBox(height: 8),
          ...ex.formTips.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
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
    );
  }

  Widget _bottomBar(AppState state, Exercise ex) {
    final isLast = _exerciseIndex == widget.template.exerciseIds.length - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      decoration: BoxDecoration(
        color: GgColors.bg.withValues(alpha: 0.92),
        border: const Border(top: BorderSide(color: GgColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: NeonButton(
              label: 'セット完了',
              icon: Icons.check_rounded,
              onPressed: _completeSet,
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: GgColors.surfaceAlt,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => isLast ? _finish(state) : _skipExercise(state),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                child: Text(
                  isLast ? '終了' : 'スキップ',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: GgColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// インターバル。目的別に秒数が変わる（旧 GYMGO 仕様を継承）。
  Widget _restOverlay(AppState state) {
    final total = state.intervalSeconds;
    final ratio = total == 0 ? 0.0 : _remaining / total;

    return Positioned.fill(
      child: ColoredBox(
        color: GgColors.bg.withValues(alpha: 0.94),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('REST', style: GgText.label.copyWith(fontSize: 13)),
              const SizedBox(height: 24),
              SizedBox(
                width: 210,
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 210,
                      height: 210,
                      child: CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 8,
                        backgroundColor: GgColors.surfaceAlt,
                        valueColor: const AlwaysStoppedAnimation(
                          GgColors.neonBright,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_remaining',
                          style: GgText.stat.copyWith(fontSize: 68),
                        ),
                        const Text(
                          '秒',
                          style: TextStyle(
                            fontSize: 13,
                            color: GgColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text(
                '${state.goal.label}のインターバルは$total秒です',
                style: GgText.body,
              ),
              const SizedBox(height: 26),
              TextButton(
                onPressed: _skipRest,
                child: const Text(
                  'スキップして次へ',
                  style: TextStyle(color: GgColors.neonBright),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 成長ループの体感ポイント。ここだけ強い光を使う。
  Widget _recordOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(
          color: GgColors.bg.withValues(alpha: 0.72),
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.elasticOut,
              builder: (context, s, child) =>
                  Transform.scale(scale: s, child: child),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 26),
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: GgColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: GgColors.success, width: 1.6),
                  boxShadow: neonGlow(GgColors.success, strength: 1.4),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 44,
                      color: GgColors.success,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'RECORD UPDATE',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: GgColors.success,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('推定MAXを更新しました', style: GgText.body),
                    const SizedBox(height: 12),
                    Text(
                      _recordText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: GgColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmQuit(AppState state) async {
    if (_logs.values.every((v) => v.isEmpty)) {
      Navigator.of(context).pop();
      return;
    }
    final quit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GgColors.surface,
        title: const Text('トレーニングを終了しますか？', style: GgText.title),
        content: const Text('ここまでの記録は保存されます。', style: GgText.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('続ける'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              '記録して終了',
              style: TextStyle(color: GgColors.neonBright),
            ),
          ),
        ],
      ),
    );
    if (quit == true && mounted) _finish(state);
  }
}
