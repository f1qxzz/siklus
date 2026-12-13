enum PredictionConfidence { none, low, medium, high }

class CycleSample {
  const CycleSample({required this.start, required this.end});

  final DateTime start;
  final DateTime? end;
}

class PredictionResult {
  const PredictionResult({
    required this.start,
    required this.end,
    required this.confidence,
    required this.cyclesUsed,
    required this.explanation,
  });

  final DateTime? start;
  final DateTime? end;
  final PredictionConfidence confidence;
  final int cyclesUsed;
  final String explanation;
}

abstract final class PredictionEngine {
  static PredictionResult predict({
    required List<CycleSample> cycles,
    required int profileAverageLength,
  }) {
    final valid =
        cycles
            .where(
              (cycle) => cycle.end == null || !cycle.end!.isBefore(cycle.start),
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final recent = valid.length <= 6 ? valid : valid.sublist(valid.length - 6);
    if (recent.isEmpty) {
      return const PredictionResult(
        start: null,
        end: null,
        confidence: PredictionConfidence.none,
        cyclesUsed: 0,
        explanation: 'Belum ada catatan siklus untuk membuat perkiraan.',
      );
    }

    final intervals = <int>[];
    for (var index = 1; index < recent.length; index += 1) {
      final length = recent[index].start
          .difference(recent[index - 1].start)
          .inDays;
      if (length >= 15 && length <= 90) intervals.add(length);
    }
    final dataPoints = intervals.isEmpty ? [profileAverageLength] : intervals;
    final weighted = _weightedAverage(dataPoints);
    final spread = _spread(dataPoints);
    final confidence = _confidence(recent.length, spread, intervals.length);
    final center = _dateOnly(
      recent.last.start.add(Duration(days: weighted.round())),
    );
    final radius = switch (confidence) {
      PredictionConfidence.high => 1,
      PredictionConfidence.medium => 3,
      PredictionConfidence.low => 4,
      PredictionConfidence.none => 0,
    };
    return PredictionResult(
      start: _dateOnly(center.subtract(Duration(days: radius))),
      end: _dateOnly(center.add(Duration(days: radius))),
      confidence: confidence,
      cyclesUsed: recent.length,
      explanation: _explanation(confidence, recent.length, spread),
    );
  }

  static double _weightedAverage(List<int> values) {
    var weightedSum = 0;
    var weightSum = 0;
    for (var index = 0; index < values.length; index += 1) {
      final weight = index + 1;
      weightedSum += values[index] * weight;
      weightSum += weight;
    }
    return weightedSum / weightSum;
  }

  static int _spread(List<int> values) {
    final sorted = values.toList()..sort();
    return sorted.last - sorted.first;
  }

  static PredictionConfidence _confidence(
    int cycleCount,
    int spread,
    int intervals,
  ) {
    if (intervals == 0) return PredictionConfidence.low;
    if (cycleCount >= 3 && spread <= 3) return PredictionConfidence.high;
    if (cycleCount >= 2 && spread <= 7) return PredictionConfidence.medium;
    return PredictionConfidence.low;
  }

  static String _explanation(
    PredictionConfidence confidence,
    int count,
    int spread,
  ) => switch (confidence) {
    PredictionConfidence.high =>
      'Berdasarkan $count siklus dengan variasi $spread hari.',
    PredictionConfidence.medium =>
      'Berdasarkan $count siklus; rentang diperlebar sesuai variasi data.',
    PredictionConfidence.low =>
      'Data masih terbatas; perkiraan memiliki rentang lebar.',
    PredictionConfidence.none => 'Belum ada data yang cukup.',
  };

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
