class WeekDay {
  const WeekDay({required this.label, required this.trained, required this.isToday});
  final String label;
  final bool trained;
  final bool isToday;
}

/// Seven entries, Monday first, for the week containing [today].
List<WeekDay> weekDots(Set<DateTime> trainedDays, DateTime today) {
  const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  final monday = DateTime(today.year, today.month, today.day - (today.weekday - 1));
  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  return [
    for (var i = 0; i < 7; i++)
      () {
        // DateTime() normalizes day overflow across months; avoids DST drift of add(Duration).
        final day = DateTime(monday.year, monday.month, monday.day + i);
        return WeekDay(
          label: labels[i],
          trained: trainedDays.any((d) => sameDay(d, day)),
          isToday: sameDay(day, today),
        );
      }(),
  ];
}
