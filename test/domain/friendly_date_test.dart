import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/friendly_date.dart';

void main() {
  final now = DateTime(2026, 11, 10, 20, 0);

  test('today shows 12-hour time', () {
    expect(friendlyDate(DateTime(2026, 11, 10, 19, 41), now), 'Today 7:41 PM');
    expect(friendlyDate(DateTime(2026, 11, 10, 12, 5), now), 'Today 12:05 PM');
    expect(friendlyDate(DateTime(2026, 11, 10, 0, 5), now), 'Today 12:05 AM');
    expect(friendlyDate(DateTime(2026, 11, 10, 9, 3), now), 'Today 9:03 AM');
  });

  test('previous calendar day is Yesterday, by calendar not 24h', () {
    expect(friendlyDate(DateTime(2026, 11, 9, 0, 1), now), 'Yesterday');
    expect(friendlyDate(DateTime(2026, 11, 9, 23, 59), now), 'Yesterday');
    // 23h ago but previous calendar day
    expect(friendlyDate(DateTime(2026, 11, 9, 21, 0), now), 'Yesterday');
    // just under 24h ago, same calendar day
    final late = DateTime(2026, 11, 10, 0, 30);
    expect(friendlyDate(DateTime(2026, 11, 10, 0, 5), late), 'Today 12:05 AM');
  });

  test('older same year has weekday, month, day', () {
    expect(friendlyDate(DateTime(2026, 11, 3, 8), now), 'Tue, Nov 3');
    expect(friendlyDate(DateTime(2026, 11, 8, 8), now), 'Sun, Nov 8');
  });

  test('older different year adds the year', () {
    expect(friendlyDate(DateTime(2025, 12, 31, 8), now), 'Wed, Dec 31, 2025');
  });

  test('yesterday across a year boundary', () {
    expect(
      friendlyDate(DateTime(2025, 12, 31, 23), DateTime(2026, 1, 1, 1)),
      'Yesterday',
    );
  });
}
