import 'package:flutter/material.dart';

/// GYMGO のカラーパレット。
/// 旧 GYMGO の「青・サイバー」路線を継承しつつ、ダークテーマに再構成している。
class GgColors {
  static const bg = Color(0xFF070B14);
  static const surface = Color(0xFF0F1626);
  static const surfaceAlt = Color(0xFF16203A);
  static const line = Color(0xFF23304F);

  /// アクセント（旧資料の #3CA4E9 / #52C0F4 を継承）
  static const neon = Color(0xFF3CA4E9);
  static const neonBright = Color(0xFF52C0F4);

  /// 達成・MAX更新の表現
  static const success = Color(0xFF2BE8C8);
  static const gold = Color(0xFFFFC94A);
  static const danger = Color(0xFFFF6B7A);

  static const textPrimary = Color(0xFFE8F1FF);
  static const textSecondary = Color(0xFF8FA3C4);
  static const textFaint = Color(0xFF5A6C8C);
}

class GgText {
  /// 数値表示用。太く・大きく・字間を締める。
  static const stat = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w900,
    color: GgColors.textPrimary,
    height: 1.0,
    letterSpacing: -1,
  );

  static const statSmall = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w900,
    color: GgColors.textPrimary,
    height: 1.0,
    letterSpacing: -0.5,
  );

  /// 見出しラベル（英字・字間広め＝サイバー感）
  static const label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: GgColors.textFaint,
    letterSpacing: 2.0,
  );

  static const title = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: GgColors.textPrimary,
  );

  static const body = TextStyle(
    fontSize: 13,
    color: GgColors.textSecondary,
    height: 1.5,
  );
}

ThemeData buildGymgoTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: GgColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: GgColors.neon,
      secondary: GgColors.success,
      surface: GgColors.surface,
      error: GgColors.danger,
    ),
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: GgColors.textPrimary,
        letterSpacing: 0.5,
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: GgColors.neon,
      thumbColor: GgColors.neonBright,
    ),
  );
}

/// ネオンの光彩。乱発するとチープになるので「達成」「MAX更新」に限定して使う。
List<BoxShadow> neonGlow(Color color, {double strength = 1.0}) => [
  BoxShadow(
    color: color.withValues(alpha: 0.45 * strength),
    blurRadius: 18 * strength,
    spreadRadius: 1,
  ),
  BoxShadow(
    color: color.withValues(alpha: 0.18 * strength),
    blurRadius: 44 * strength,
    spreadRadius: 6,
  ),
];
