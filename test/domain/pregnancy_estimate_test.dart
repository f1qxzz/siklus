import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/domain/pregnancy_estimate.dart';

void main() {
  group('PregnancyEstimate', () {
    final lmp = DateTime(2026, 1, 1);

    test('hari pertama: minggu ditampilkan 1, trimester 1, HPL = LMP + 280', () {
      final e = PregnancyEstimate(lmp: lmp, today: lmp);
      expect(e.daysSinceLmp, 0);
      expect(e.weeks, 0);
      expect(e.displayWeeks, 1);
      expect(e.trimester, 1);
      expect(e.dueDate, DateTime(2026, 10, 8));
      expect(e.overdue, isFalse);
    });

    test('batas trimester pakai minggu genap', () {
      PregnancyEstimate at(int days) =>
          PregnancyEstimate(lmp: lmp, today: lmp.add(Duration(days: days)));

      expect(at(97).weeks, 13);
      expect(at(97).trimester, 1);
      expect(at(98).weeks, 14);
      expect(at(98).trimester, 2);
      expect(at(195).trimester, 2);
      expect(at(196).weeks, 28);
      expect(at(196).trimester, 3);
    });

    test('overdue hanya setelah hari HPL', () {
      PregnancyEstimate at(int days) =>
          PregnancyEstimate(lmp: lmp, today: lmp.add(Duration(days: days)));

      expect(at(280).overdue, isFalse);
      expect(at(281).overdue, isTrue);
    });

    test('waktu dalam sehari diabaikan, LMP masa depan di-clamp ke 0', () {
      final e = PregnancyEstimate(
        lmp: DateTime(2026, 1, 1, 23),
        today: DateTime(2026, 1, 1, 1),
      );
      expect(e.daysSinceLmp, 0);

      final future = PregnancyEstimate(lmp: DateTime(2026, 1, 10), today: lmp);
      expect(future.daysSinceLmp, 0);
    });
  });
}
