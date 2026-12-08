import 'package:flutter_test/flutter_test.dart';
import 'package:sahaara_ai/models/medicine.dart';

void main() {
  const med = Medicine(
    id: '1',
    name: 'Metformin',
    dosage: '500 mg',
    type: MedType.tablet,
    meal: MealTiming.afterMeal,
    hour: 9,
    minute: 0,
  );

  test('status changes through the day', () {
    expect(med.statusAt(DateTime(2026, 12, 8, 8, 0)), DoseStatus.upcoming);
    expect(med.statusAt(DateTime(2026, 12, 8, 9, 30)), DoseStatus.dueNow);
    expect(med.statusAt(DateTime(2026, 12, 8, 11, 0)), DoseStatus.missed);
  });

  test('marked taken is reported as taken today only', () {
    final taken = med.copyWith(lastTaken: '2026-12-08');
    expect(taken.statusAt(DateTime(2026, 12, 8, 11, 0)), DoseStatus.taken);
    expect(taken.statusAt(DateTime(2026, 12, 9, 8, 0)), DoseStatus.upcoming);
  });

  test('time label uses 12 hour clock', () {
    expect(med.timeLabel, '9:00 AM');
  });
}
