import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/domain/period_validation.dart';
import 'package:siklus/domain/prediction_engine.dart';

void main() {
  group('PeriodValidation', () {
    test('accepts documented cycle and period boundaries', () {
      expect(PeriodValidation.cycleLengthError(15), isNull);
      expect(PeriodValidation.cycleLengthError(90), isNull);
      expect(PeriodValidation.periodLengthError(1), isNull);
      expect(PeriodValidation.periodLengthError(14), isNull);
    });

    test('rejects values outside documented ranges', () {
      expect(PeriodValidation.cycleLengthError(14), isNotNull);
      expect(PeriodValidation.cycleLengthError(91), isNotNull);
      expect(PeriodValidation.periodLengthError(0), isNotNull);
      expect(PeriodValidation.periodLengthError(15), isNotNull);
    });

    test('validates sleep step and notes length', () {
      expect(PeriodValidation.sleepHoursError(7.5), isNull);
      expect(PeriodValidation.sleepHoursError(7.3), isNotNull);
      expect(PeriodValidation.sleepHoursError(24.5), isNotNull);
      expect(PeriodValidation.notesError('a' * 1000), isNull);
      expect(PeriodValidation.notesError('a' * 1001), isNotNull);
    });

    test('validates meds length', () {
      expect(PeriodValidation.medsError(null), isNull);
      expect(PeriodValidation.medsError('Ibuprofen 400 mg'), isNull);
      expect(PeriodValidation.medsError('x' * 300), isNull);
      expect(PeriodValidation.medsError('x' * 301), isNotNull);
    });
  });

  group('PredictionEngine', () {
    test('does not predict a date without completed cycles', () {
      final result = PredictionEngine.predict(
        cycles: const [],
        profileAverageLength: 28,
      );
      expect(result.confidence, PredictionConfidence.none);
      expect(result.start, isNull);
      expect(result.end, isNull);
    });

    test('returns a wide low-confidence range from one completed cycle', () {
      final result = PredictionEngine.predict(
        cycles: [
          CycleSample(start: DateTime(2026, 1, 1), end: DateTime(2026, 1, 5)),
        ],
        profileAverageLength: 28,
      );
      expect(result.confidence, PredictionConfidence.low);
      expect(result.start, DateTime(2026, 1, 25));
      expect(result.end, DateTime(2026, 2, 2));
    });

    test('uses the current cycle start to predict the next period', () {
      final result = PredictionEngine.predict(
        cycles: [CycleSample(start: DateTime(2026, 1, 1), end: null)],
        profileAverageLength: 28,
      );

      expect(result.start, DateTime(2026, 1, 25));
      expect(result.end, DateTime(2026, 2, 2));
      expect(result.confidence, PredictionConfidence.low);
    });

    test('uses at most six cycles and marks stable repeated cycles higher', () {
      final cycles = List.generate(
        7,
        (index) => CycleSample(
          start: DateTime(2025, 7 + index, 1),
          end: DateTime(2025, 7 + index, 5),
        ),
      );
      final result = PredictionEngine.predict(
        cycles: cycles,
        profileAverageLength: 28,
      );
      expect(result.cyclesUsed, 6);
      expect(result.confidence, PredictionConfidence.high);
      expect(result.start, isNotNull);
      expect(result.end, isNotNull);
      expect(result.start!.isBefore(result.end!), isTrue);
    });
  });
}
