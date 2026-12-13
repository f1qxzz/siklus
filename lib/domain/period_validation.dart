abstract final class PeriodValidation {
  static String? cycleLengthError(int value) =>
      value < 15 || value > 90 ? 'Panjang siklus harus 15–90 hari.' : null;

  static String? periodLengthError(int value) =>
      value < 1 || value > 14 ? 'Lama haid harus 1–14 hari.' : null;

  static String? sleepHoursError(double? value) {
    if (value == null) {
      return null;
    }
    if (value < 0 || value > 24) return 'Durasi tidur harus 0–24 jam.';
    if ((value * 2) % 1 != 0) {
      return 'Durasi tidur harus memakai kelipatan 0,5 jam.';
    }
    return null;
  }

  static String? weightError(double? value) {
    if (value == null) return null;
    if (value < 30 || value > 250) return 'Berat badan harus 30–250 kg.';
    if ((value * 10).roundToDouble() != value * 10) {
      return 'Berat badan harus memakai kelipatan 0,1 kg.';
    }
    return null;
  }

  static String? activityError(int? value) {
    if (value == null) return null;
    if (value < 0 || value > 600) return 'Aktivitas fisik harus 0–600 menit.';
    return null;
  }

  static String? notesError(String? value) =>
      value != null && value.length > 1000
      ? 'Catatan maksimal 1.000 karakter.'
      : null;

  static String? medsError(String? value) => value != null && value.length > 300
      ? 'Obat maksimal 300 karakter.'
      : null;

  static DateTime? localDate(DateTime value) {
    if (value.isUtc) return null;
    return DateTime(value.year, value.month, value.day);
  }

  static bool isReasonableBirthYear(int value, {int? currentYear}) {
    final year = currentYear ?? DateTime.now().year;
    return value >= year - 120 && value <= year - 15;
  }
}
