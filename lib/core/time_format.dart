String formatDuration(Duration value) {
  final hours = value.inHours;
  final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) return '$hours:$minutes:$seconds';
  return '$minutes:$seconds';
}

String formatBytesPerSecond(int value) {
  if (value < 1024) return '$value B/s';
  if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KB/s';
  return '${(value / 1024 / 1024).toStringAsFixed(1)} MB/s';
}
