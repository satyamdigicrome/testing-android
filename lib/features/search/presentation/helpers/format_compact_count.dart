/// Compact display for verified backend post counts (keeps full int in models).
String formatCompactCount(int count) {
  if (count < 0) return '0';
  if (count < 1000) return '$count';
  if (count < 1000000) {
    final rounded = (count / 100).round() / 10;
    if (rounded == rounded.roundToDouble()) {
      return '${rounded.toInt()}K';
    }
    return '${rounded}K';
  }
  final rounded = ((count / 1000000) * 10).round() / 10;
  if (rounded == rounded.roundToDouble()) {
    return '${rounded.toInt()}M';
  }
  return '${rounded}M';
}
