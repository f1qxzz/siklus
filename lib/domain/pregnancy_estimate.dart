class PregnancyEstimate {
  const PregnancyEstimate({required this.lmp, required this.today});

  final DateTime lmp;
  final DateTime today;

  static DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  int get daysSinceLmp {
    final days = _day(today).difference(_day(lmp)).inDays;
    // ponytail: LMP masa depan di-clamp ke 0; validasi tanggal tetap di UI date picker
    return days < 0 ? 0 : days;
  }

  int get weeks => daysSinceLmp ~/ 7;

  int get displayWeeks => weeks < 1 ? 1 : weeks;

  int get trimester {
    if (weeks <= 13) return 1;
    if (weeks <= 27) return 2;
    return 3;
  }

  DateTime get dueDate => _day(lmp).add(const Duration(days: 280));

  bool get overdue => _day(today).isAfter(dueDate);
}
