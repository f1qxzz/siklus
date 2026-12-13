import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/domain/calendar_day_state.dart';

void main() {
  final today = DateTime(2026, 11, 11);

  test('marks an actual period before today as history', () {
    expect(
      CalendarDayStateResolver.resolve(
        date: DateTime(2026, 11, 10),
        today: today,
        hasActualPeriod: true,
      ),
      CalendarDayState.history,
    );
  });

  test('marks an actual period today as ongoing', () {
    expect(
      CalendarDayStateResolver.resolve(
        date: today,
        today: today,
        hasActualPeriod: true,
      ),
      CalendarDayState.ongoing,
    );
  });

  test('marks every future prediction boundary as upcoming', () {
    for (final date in [DateTime(2026, 11, 14), DateTime(2026, 11, 18)]) {
      expect(
        CalendarDayStateResolver.resolve(
          date: date,
          today: today,
          hasActualPeriod: false,
          predictionStart: DateTime(2026, 11, 14),
          predictionEnd: DateTime(2026, 11, 18),
        ),
        CalendarDayState.upcoming,
      );
    }
  });

  test('gives actual period priority over prediction', () {
    expect(
      CalendarDayStateResolver.resolve(
        date: DateTime(2026, 11, 14),
        today: today,
        hasActualPeriod: true,
        predictionStart: DateTime(2026, 11, 14),
        predictionEnd: DateTime(2026, 11, 18),
      ),
      CalendarDayState.history,
    );
  });

  test('does not label a past or current prediction as upcoming', () {
    expect(
      CalendarDayStateResolver.resolve(
        date: today,
        today: today,
        hasActualPeriod: false,
        predictionStart: DateTime(2026, 11, 8),
        predictionEnd: DateTime(2026, 11, 12),
      ),
      CalendarDayState.none,
    );
  });
}
