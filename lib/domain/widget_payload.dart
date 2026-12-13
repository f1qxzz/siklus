String buildWidgetSubtitle({
  required String reproductiveMode,
  String? nextPeriodLabel,
  int? pregnancyWeeks,
}) {
  return switch (reproductiveMode) {
    'pregnant' => pregnancyWeeks == null
        ? 'Hamil · catat kondisi hari ini'
        : 'Hamil · minggu ke-$pregnancyWeeks',
    'perimenopause' => 'Perimenopause · catat haid & gejala',
    _ => nextPeriodLabel == null
        ? 'Belum ada catatan'
        : 'Haid berikutnya: $nextPeriodLabel',
  };
}
