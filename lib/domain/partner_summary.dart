String buildPartnerSummary({
  required String? lastPeriodLabel,
  required int averageCycleLength,
  required int averagePeriodLength,
  String? nextPeriodLabel,
}) {
  return [
    'Ringkasan Siklus',
    '',
    if (lastPeriodLabel != null) 'Haid terakhir: $lastPeriodLabel',
    'Rata-rata siklus: $averageCycleLength hari',
    'Rata-rata lama haid: $averagePeriodLength hari',
    if (nextPeriodLabel != null) 'Perkiraan haid berikutnya: $nextPeriodLabel',
    '',
    'Dibuat dari aplikasi Siklus. Perkiraan, bukan diagnosis atau jaminan.',
  ].join('\n');
}
