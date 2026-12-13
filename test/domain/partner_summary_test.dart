import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/domain/partner_summary.dart';

void main() {
  group('buildPartnerSummary', () {
    test('merangkum data siklus dengan disclaimer', () {
      final text = buildPartnerSummary(
        lastPeriodLabel: '12 Oktober 2026',
        averageCycleLength: 28,
        averagePeriodLength: 5,
        nextPeriodLabel: '9 November 2026 – 14 November 2026',
      );
      expect(text, contains('Ringkasan Siklus'));
      expect(text, contains('Haid terakhir: 12 Oktober 2026'));
      expect(text, contains('Rata-rata siklus: 28 hari'));
      expect(text, contains('Rata-rata lama haid: 5 hari'));
      expect(text, contains('Perkiraan haid berikutnya: 9 November 2026'));
      expect(text, contains('bukan diagnosis atau jaminan'));
    });

    test('data kosong dihilangkan tanpa baris kosong ganda', () {
      final text = buildPartnerSummary(
        lastPeriodLabel: null,
        averageCycleLength: 30,
        averagePeriodLength: 4,
        nextPeriodLabel: null,
      );
      expect(text, contains('Rata-rata siklus: 30 hari'));
      expect(text, isNot(contains('Haid terakhir')));
      expect(text, isNot(contains('Perkiraan haid berikutnya')));
      expect(text, isNot(contains('\n\n\n')));
    });
  });
}
