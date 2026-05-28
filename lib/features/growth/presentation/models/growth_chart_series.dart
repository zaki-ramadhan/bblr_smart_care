import '../../../../data/models/weight_entry.dart';

class GrowthChartPoint {
  const GrowthChartPoint({
    required this.slotIndex,
    required this.visibleWeek,
    required this.measuredAt,
    required this.weightGram,
  });

  final int slotIndex;
  final int visibleWeek;
  final DateTime measuredAt;
  final int weightGram;
}

class GrowthChartSeries {
  const GrowthChartSeries({required this.selectedWeeks, required this.points});

  final int selectedWeeks;
  final List<GrowthChartPoint> points;

  bool get isEmpty => points.isEmpty;
  bool get hasEnoughDataForTrend => points.length >= 2;

  GrowthChartPoint? get firstPoint => isEmpty ? null : points.first;
  GrowthChartPoint? get lastPoint => isEmpty ? null : points.last;

  int get elapsedWeeks {
    if (!hasEnoughDataForTrend) {
      return 0;
    }
    final elapsed = lastPoint!.slotIndex - firstPoint!.slotIndex;
    return elapsed <= 0 ? 1 : elapsed;
  }

  int get totalGainGram {
    if (!hasEnoughDataForTrend) {
      return 0;
    }
    return lastPoint!.weightGram - firstPoint!.weightGram;
  }

  double get averageWeeklyGainGram {
    if (!hasEnoughDataForTrend) {
      return 0;
    }
    return totalGainGram / elapsedWeeks;
  }
}

GrowthChartSeries buildGrowthChartSeries(
  List<WeightEntry> entries, {
  required int selectedWeeks,
}) {
  if (entries.isEmpty) {
    return GrowthChartSeries(selectedWeeks: selectedWeeks, points: const []);
  }

  final sortedEntries = [...entries]
    ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
  final latestEntryDate = _startOfDay(sortedEntries.last.measuredAt);
  final bucketEntries = <int, WeightEntry>{};

  for (final entry in sortedEntries) {
    final dayDifference = latestEntryDate
        .difference(_startOfDay(entry.measuredAt))
        .inDays;
    final weeksFromLatest = dayDifference ~/ 7;

    if (weeksFromLatest < 0 || weeksFromLatest >= selectedWeeks) {
      continue;
    }

    final slotIndex = selectedWeeks - weeksFromLatest - 1;
    bucketEntries[slotIndex] = entry;
  }

  final points = bucketEntries.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return GrowthChartSeries(
    selectedWeeks: selectedWeeks,
    points: points
        .map(
          (entry) => GrowthChartPoint(
            slotIndex: entry.key,
            visibleWeek: entry.key + 1,
            measuredAt: entry.value.measuredAt,
            weightGram: entry.value.weightGram,
          ),
        )
        .toList(growable: false),
  );
}

DateTime _startOfDay(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}
