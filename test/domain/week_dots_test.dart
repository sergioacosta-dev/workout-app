import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/week_dots.dart';

void main() {
  test('weekDots marks trained days and today', () {
    // 2026-11-11 is a Wednesday.
    final dots = weekDots({DateTime(2026, 11, 9)}, DateTime(2026, 11, 11, 15));
    expect(dots.map((d) => d.label).join(), 'MTWTFSS');
    expect(dots[0].trained, isTrue);
    expect(dots[1].trained, isFalse);
    expect(dots[2].isToday, isTrue);
    expect(dots.where((d) => d.isToday), hasLength(1));
  });

  test('weekDots matches by calendar day regardless of time', () {
    final dots = weekDots({DateTime(2026, 11, 10, 23, 59)}, DateTime(2026, 11, 11, 0, 5));
    expect(dots[1].trained, isTrue);
    expect(dots[0].trained, isFalse);
  });

  test('weekDots handles Sunday as the last entry', () {
    final dots = weekDots({DateTime(2026, 11, 15)}, DateTime(2026, 11, 15, 9));
    expect(dots, hasLength(7));
    expect(dots[6].isToday, isTrue);
    expect(dots[6].trained, isTrue);
    expect(dots[0].isToday, isFalse);
  });
}
