import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// 背景のヘキサゴン（六角形）グリッド。
/// 旧 GYMGO の「サイバー・ヘキサグラム」路線を、主張しすぎない濃度で継承している。
class HexBackground extends StatelessWidget {
  const HexBackground({super.key, this.child, this.glow = true});

  final Widget? child;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0B1424), GgColors.bg],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(painter: _HexPainter(glow: glow)),
        ),
        if (child != null) Positioned.fill(child: child!),
      ],
    );
  }
}

class _HexPainter extends CustomPainter {
  _HexPainter({required this.glow});
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (glow) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            GgColors.neon.withValues(alpha: 0.16),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.5, -size.height * 0.1),
            radius: size.width * 0.9,
          ),
        );
      canvas.drawRect(Offset.zero & size, glowPaint);
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = GgColors.neon.withValues(alpha: 0.07);

    const r = 34.0;
    final dx = r * 1.5;
    final dy = r * math.sqrt(3);

    for (var col = -1; col * dx < size.width + r; col++) {
      for (var row = -1; row * dy < size.height + r; row++) {
        final cx = col * dx;
        final cy = row * dy + (col.isEven ? 0 : dy / 2);
        canvas.drawPath(_hexPath(Offset(cx, cy), r), stroke);
      }
    }
  }

  Path _hexPath(Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 6; i++) {
      final a = math.pi / 3 * i;
      final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    return p;
  }

  @override
  bool shouldRepaint(covariant _HexPainter oldDelegate) => false;
}

/// 標準のカード。
class GgCard extends StatelessWidget {
  const GgCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderColor,
    this.glowColor,
    this.margin,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? glowColor;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: GgColors.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? GgColors.line, width: 1),
        boxShadow: glowColor != null ? neonGlow(glowColor!, strength: 0.5) : null,
      ),
      child: child,
    );

    return Container(
      margin: margin,
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: content,
              ),
            ),
    );
  }
}

/// セクション見出し（英字ラベル＋日本語）。
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.en, {super.key, this.ja, this.trailing});

  final String en;
  final String? ja;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 3,
            height: 14,
            margin: const EdgeInsets.only(right: 8, bottom: 1),
            decoration: BoxDecoration(
              color: GgColors.neon,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(en, style: GgText.label.copyWith(color: GgColors.neonBright)),
          // 見出しが長いときは日本語側を縮めて、右端のボタンを押し出さない
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                ja ?? '',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: GgColors.textSecondary,
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// 数値を大きく見せるブロック。
class StatBlock extends StatelessWidget {
  const StatBlock({
    super.key,
    required this.value,
    required this.unit,
    required this.caption,
    this.color = GgColors.textPrimary,
    this.big = false,
  });

  final String value;
  final String unit;
  final String caption;
  final Color color;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(caption, style: GgText.label),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: (big ? GgText.stat : GgText.statSmall).copyWith(
                    color: color,
                  ),
                ),
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 3),
              Text(
                unit,
                style: TextStyle(
                  fontSize: big ? 14 : 11,
                  fontWeight: FontWeight.w700,
                  color: color.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// 優先度バッジ（◎ / ○ / △）。
class PriorityChip extends StatelessWidget {
  const PriorityChip(this.mark, {super.key, required this.color});
  final String mark;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        mark,
        style: TextStyle(
          fontSize: 12,
          height: 1.0,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// 主要ボタン。
class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = GgColors.neon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        width: expand ? double.infinity : null,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled ? neonGlow(color, strength: 0.45) : null,
        ),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19, color: GgColors.bg),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: GgColors.bg,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// PC で開いたときに、スマホの画面幅で表示するための枠。
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});
  final Widget child;

  static const double phoneWidth = 412;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // スマホ幅ならそのまま全画面で表示する
        if (constraints.maxWidth < phoneWidth + 80) return child;

        final h = math.min(constraints.maxHeight - 48, 880.0);
        return ColoredBox(
          color: const Color(0xFF05080F),
          child: Center(
            child: Container(
              width: phoneWidth,
              height: h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: GgColors.line, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: GgColors.neon.withValues(alpha: 0.12),
                    blurRadius: 60,
                    spreadRadius: 4,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
