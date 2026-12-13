import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/domain/widget_payload.dart';

void main() {
  group('buildWidgetSubtitle', () {
    test('mode standar menampilkan prediksi haid berikutnya', () {
      expect(
        buildWidgetSubtitle(
          reproductiveMode: 'standard',
          nextPeriodLabel: '14 November 2026',
        ),
        'Haid berikutnya: 14 November 2026',
      );
      expect(buildWidgetSubtitle(reproductiveMode: 'standard'), 'Belum ada catatan');
    });

    test('mode hamil menampilkan minggu kehamilan', () {
      expect(
        buildWidgetSubtitle(reproductiveMode: 'pregnant', pregnancyWeeks: 7),
        'Hamil · minggu ke-7',
      );
      expect(buildWidgetSubtitle(reproductiveMode: 'pregnant'), 'Hamil · catat kondisi hari ini');
    });

    test('mode perimenopause menampilkan pengingat pencatatan', () {
      expect(
        buildWidgetSubtitle(reproductiveMode: 'perimenopause'),
        'Perimenopause · catat haid & gejala',
      );
    });
  });
}
