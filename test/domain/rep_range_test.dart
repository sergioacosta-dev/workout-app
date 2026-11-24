import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/rep_range.dart';

void main() {
  test('range is target minus 2 to target plus 2', () {
    expect(repRange(10), (min: 8, max: 12));
  });

  test('range never starts below 1', () {
    expect(repRange(2), (min: 1, max: 4));
    expect(repRange(1), (min: 1, max: 3));
  });

  test('formatRepRange uses an en dash', () {
    expect(formatRepRange(10), '8–12');
    expect(formatRepRange(2), '1–4');
  });

  group('prescriptionText', () {
    test('reps show as a range', () {
      expect(prescriptionText(3, 10, null), '3 x 8–12 reps');
    });
    test('a hold shows seconds', () {
      expect(prescriptionText(2, null, 30), '2 x 30s');
    });
    test('neither reps nor duration shows just the sets', () {
      expect(prescriptionText(3, null, null), '3 sets');
      expect(prescriptionText(1, null, null), '1 set');
    });
  });
}
