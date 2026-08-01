/// 表示用の整形ヘルパー。
String fmtKg(double v) {
  if (v <= 0) return '—';
  return v == v.roundToDouble()
      ? v.round().toString()
      : v.toStringAsFixed(1);
}

/// 総挙上量。1トンを超えたら t 表記にする（達成感が出る単位に切り替える）。
(String value, String unit) fmtVolume(double kg) {
  if (kg >= 1000) {
    return ((kg / 1000).toStringAsFixed(1), 't');
  }
  return (kg.round().toString(), 'kg');
}

String fmtDate(DateTime d) => '${d.month}/${d.day}';

String fmtDateFull(DateTime d) => '${d.year}年${d.month}月${d.day}日';

const weekdayLabels = ['月', '火', '水', '木', '金', '土', '日'];
