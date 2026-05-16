String formatCountdown(int seconds) {
  final s = seconds.clamp(0, 86400);
  final m = s ~/ 60;
  final r = s % 60;
  return '${m.toString().padLeft(2, '0')}:${r.toString().padLeft(2, '0')}';
}
