const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Today 7:41 PM", "Yesterday", or "Mon, Nov 3" (plus ", 2025" if the year
/// differs from [now]'s). Compares calendar days, not 24h spans.
String friendlyDate(DateTime dt, DateTime now) {
  final day = DateTime(dt.year, dt.month, dt.day);
  final today = DateTime(now.year, now.month, now.day);
  // Calendar-day difference; DateTime(y, m, d - 1) handles month/DST edges.
  if (day == today) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    return 'Today $h:$m ${dt.hour < 12 ? 'AM' : 'PM'}';
  }
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return 'Yesterday';
  }
  final base =
      '${_weekdays[dt.weekday - 1]}, ${_months[dt.month - 1]} ${dt.day}';
  return dt.year == now.year ? base : '$base, ${dt.year}';
}
