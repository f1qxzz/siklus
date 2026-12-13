enum CalendarDayState { none, history, ongoing, upcoming, fertile }

abstract final class CalendarDayStateResolver {
  static CalendarDayState resolve({
    required DateTime date,
    required DateTime today,
    required bool hasActualPeriod,
    DateTime? predictionStart,
    DateTime? predictionEnd,
    DateTime? fertileStart,
    DateTime? fertileEnd,
  }) {
    final localDate = _dateOnly(date);
    final localToday = _dateOnly(today);

    if (hasActualPeriod) {
      return localDate == localToday
          ? CalendarDayState.ongoing
          : CalendarDayState.history;
    }

    final isInPredictionRange =
        predictionStart != null &&
        predictionEnd != null &&
        !localDate.isBefore(_dateOnly(predictionStart)) &&
        !localDate.isAfter(_dateOnly(predictionEnd));
    if (localDate.isAfter(localToday) && isInPredictionRange) {
      return CalendarDayState.upcoming;
    }

    if (fertileStart != null &&
        fertileEnd != null &&
        !localDate.isBefore(_dateOnly(fertileStart)) &&
        !localDate.isAfter(_dateOnly(fertileEnd))) {
      return CalendarDayState.fertile;
    }

    return CalendarDayState.none;
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
