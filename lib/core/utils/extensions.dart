extension IntExtensions on int {
  String get minutesToHoursMinutes {
    final hrs = this ~/ 60;
    final mins = this % 60;
    if (hrs == 0) return '${mins}m';
    if (mins == 0) return '${hrs}h';
    return '${hrs}h ${mins}m';
  }
}
