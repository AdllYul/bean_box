/// 2026-11-24 14:30:15
String formatTimestamp(DateTime t) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} '
      '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
}

/// 43.2389° N  /  76.8897° E
String formatCoordinate(double value, {required bool isLatitude}) {
  final direction = isLatitude
      ? (value >= 0 ? 'N' : 'S')
      : (value >= 0 ? 'E' : 'W');
  return '${value.abs().toStringAsFixed(4)}° $direction';
}
