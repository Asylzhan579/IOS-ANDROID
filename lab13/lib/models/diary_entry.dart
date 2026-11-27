class DiaryEntry {
  final String imagePath;
  final String caption;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;

  const DiaryEntry({
    required this.imagePath,
    required this.caption,
    required this.timestamp,
    this.latitude,
    this.longitude,
  });

  bool get hasLocation => latitude != null && longitude != null;

  String get coordinatesText {
    if (!hasLocation) return 'No location';
    final lat = latitude!;
    final lng = longitude!;
    return '${lat.abs().toStringAsFixed(4)}° ${lat >= 0 ? 'N' : 'S'}, '
        '${lng.abs().toStringAsFixed(4)}° ${lng >= 0 ? 'E' : 'W'}';
  }
}

String formatTimestamp(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} '
      '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}
