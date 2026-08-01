import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// 部位別の強さを面で見せるレーダーチャート。
/// 「先月の形」を重ねることで、伸びが面積の差として一目で分かるようにしている。
class StrengthRadar extends StatelessWidget {
  const StrengthRadar({
    super.key,
    required this.labels,
    required this.values,
    this.previousValues,
    this.size = 240,
  });

  final List<String> labels;

  /// 0.0〜1.0 に正規化した現在値
  final List<double> values;

  /// 0.0〜1.0 に正規化した過去値（先月）
  final List<double>? previousValues;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RadarPainter(
            labels: labels,
            values: values,
            previousValues: previousValues,
            progress: t,
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.labels,
    required this.values,
    required this.previousValues,
    required this.progress,
  });

  final List<String> labels;
  final List<double> values;
  final List<double>? previousValues;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 4);
    final radius = math.min(size.width, size.height) / 2 - 30;
    final n = values.length;
    if (n < 3) return;

    // ── グリッド（同心の多角形） ──
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = GgColors.line;

    for (var ring = 1; ring <= 4; ring++) {
      final r = radius * ring / 4;
      canvas.drawPath(_polygon(center, r, n), grid);
    }

    // ── 軸 ──
    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      canvas.drawLine(
        center,
        center + Offset(math.cos(a) * radius, math.sin(a) * radius),
        grid,
      );
    }

    // ── 先月の形（点線・控えめ） ──
    if (previousValues != null && previousValues!.length == n) {
      final prevPath = _valuePath(center, radius, previousValues!, n, progress);
      canvas.drawPath(
        prevPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = GgColors.textFaint.withValues(alpha: 0.8),
      );
      canvas.drawPath(
        prevPath,
        Paint()..color = GgColors.textFaint.withValues(alpha: 0.10),
      );
    }

    // ── 現在の形 ──
    final path = _valuePath(center, radius, values, n, progress);
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          colors: [
            GgColors.neonBright.withValues(alpha: 0.42),
            GgColors.neon.withValues(alpha: 0.16),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = GgColors.neonBright,
    );

    // 頂点のドット
    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final v = values[i].clamp(0.0, 1.0) * progress;
      final p = center + Offset(math.cos(a) * radius * v, math.sin(a) * radius * v);
      canvas.drawCircle(p, 3.2, Paint()..color = GgColors.neonBright);
    }

    // ── ラベル ──
    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final p = center + Offset(math.cos(a) * (radius + 20), math.sin(a) * (radius + 20));
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: GgColors.textSecondary,
            letterSpacing: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  double _angle(int i, int n) => -math.pi / 2 + 2 * math.pi * i / n;

  Path _polygon(Offset c, double r, int n) {
    final p = Path();
    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final pt = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    return p;
  }

  Path _valuePath(Offset c, double r, List<double> vs, int n, double t) {
    final p = Path();
    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final v = vs[i].clamp(0.0, 1.0) * t;
      final pt = c + Offset(math.cos(a) * r * v, math.sin(a) * r * v);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    return p;
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.progress != progress || old.values != values;
}

/// 週間の達成リング。
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 92,
    this.strokeWidth = 8,
    this.color = GgColors.neonBright,
    this.child,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _RingPainter(v, strokeWidth, color),
            ),
            ?child,
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.strokeWidth, this.color);
  final double value;
  final double strokeWidth;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = GgColors.line,
    );

    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: math.pi * 1.5,
          colors: [color, GgColors.success, color],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}

/// 推定MAXの推移グラフ。
/// 使用重量ではなく「MAXの伸び」を見せることが、継続の報酬になる。
class OneRmLineChart extends StatelessWidget {
  const OneRmLineChart({
    super.key,
    required this.points,
    this.height = 150,
    this.color = GgColors.success,
  });

  /// (日付, 推定MAX kg)
  final List<(DateTime, double)> points;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text('記録が2回以上たまるとグラフが表示されます', style: GgText.body),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          size: Size.infinite,
          painter: _LinePainter(points, color, t),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.points, this.color, this.progress);
  final List<(DateTime, double)> points;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 34.0;
    const bottomPad = 20.0;
    const topPad = 10.0;

    final values = points.map((p) => p.$2).toList();
    var minV = values.reduce(math.min);
    var maxV = values.reduce(math.max);
    if (maxV - minV < 1) {
      minV -= 2;
      maxV += 2;
    }
    // 下に少し余白を作って、伸びが見やすいスケールにする
    minV = minV - (maxV - minV) * 0.25;

    final chartW = size.width - leftPad - 8;
    final chartH = size.height - bottomPad - topPad;

    Offset pos(int i) {
      final x = leftPad + chartW * (i / (points.length - 1));
      final y = topPad + chartH * (1 - (values[i] - minV) / (maxV - minV));
      return Offset(x, y);
    }

    // 横のガイドライン
    final gridPaint = Paint()
      ..color = GgColors.line.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = topPad + chartH * i / 2;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - 8, y), gridPaint);

      final label = (maxV - (maxV - minV) * i / 2).round().toString();
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(fontSize: 10, color: GgColors.textFaint),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    // 折れ線（progress に応じて左から描画）
    final visible = (points.length * progress).ceil().clamp(2, points.length);
    final line = Path()..moveTo(pos(0).dx, pos(0).dy);
    for (var i = 1; i < visible; i++) {
      line.lineTo(pos(i).dx, pos(i).dy);
    }

    // 面の塗り
    final fill = Path.from(line)
      ..lineTo(pos(visible - 1).dx, topPad + chartH)
      ..lineTo(pos(0).dx, topPad + chartH)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(0, topPad, size.width, chartH)),
    );

    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );

    // 最新の点だけ強調する
    final last = pos(visible - 1);
    canvas.drawCircle(last, 8, Paint()..color = color.withValues(alpha: 0.22));
    canvas.drawCircle(last, 4, Paint()..color = color);

    // 期間ラベル
    String fmt(DateTime d) => '${d.month}/${d.day}';
    final startTp = TextPainter(
      text: TextSpan(
        text: fmt(points.first.$1),
        style: const TextStyle(fontSize: 10, color: GgColors.textFaint),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    startTp.paint(canvas, Offset(leftPad, size.height - bottomPad + 4));

    final endTp = TextPainter(
      text: TextSpan(
        text: fmt(points.last.$1),
        style: const TextStyle(fontSize: 10, color: GgColors.textFaint),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    endTp.paint(
      canvas,
      Offset(size.width - 8 - endTp.width, size.height - bottomPad + 4),
    );
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.progress != progress || old.points != points;
}

/// 今週の実施状況（月〜日）。
class WeekDots extends StatelessWidget {
  const WeekDots({super.key, required this.pattern, required this.todayIndex});

  final List<bool> pattern;
  final int todayIndex;

  static const _labels = ['月', '火', '水', '木', '金', '土', '日'];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final done = pattern[i];
        final isToday = i == todayIndex;
        return Column(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done
                    ? GgColors.neon.withValues(alpha: 0.9)
                    : GgColors.surfaceAlt,
                shape: BoxShape.circle,
                border: isToday
                    ? Border.all(color: GgColors.success, width: 1.6)
                    : null,
                boxShadow: done ? neonGlow(GgColors.neon, strength: 0.3) : null,
              ),
              child: done
                  ? const Icon(Icons.check, size: 14, color: GgColors.bg)
                  : null,
            ),
            const SizedBox(height: 5),
            Text(
              _labels[i],
              style: TextStyle(
                fontSize: 10,
                color: isToday ? GgColors.success : GgColors.textFaint,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        );
      }),
    );
  }
}
