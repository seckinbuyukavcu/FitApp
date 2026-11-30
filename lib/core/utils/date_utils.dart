const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "yyyy-MM-dd" key used to group entries by day.
String dayKey(DateTime d) {
  final mm = d.month.toString().padLeft(2, '0');
  final dd = d.day.toString().padLeft(2, '0');
  return '${d.year}-$mm-$dd';
}

/// Midnight of the day [daysAgo] days before today.
DateTime daysAgo(int daysAgo) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo);
}

/// Chart labels for the last 7 days, oldest first: ["Tue", ..., "Today"].
List<String> lastSevenDayLabels() {
  return [
    for (var i = 6; i >= 1; i--) weekdayShort[daysAgo(i).weekday - 1],
    'Today',
  ];
}

/// "08:05"
String clockText(DateTime t) {
  final hh = t.hour.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// 300.0 -> "300", 12.5 -> "12.5"
String formatAmount(double value) {
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}
