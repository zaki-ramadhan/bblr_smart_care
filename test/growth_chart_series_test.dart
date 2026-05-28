import 'package:bblr_smart_care/data/models/weight_entry.dart';
import 'package:bblr_smart_care/features/growth/presentation/models/growth_chart_series.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildGrowthChartSeries', () {
    test('uses real measuredAt windows for 4, 8, and 12 weeks', () {
      final entries = [
        _entry('w0-a', DateTime(2026, 1, 1), 1900),
        _entry('w0-b', DateTime(2026, 1, 3), 1950),
        _entry('w2', DateTime(2026, 1, 15), 2050),
        _entry('w5', DateTime(2026, 2, 5), 2200),
        _entry('w8', DateTime(2026, 2, 26), 2350),
        _entry('w11', DateTime(2026, 3, 19), 2500),
      ];

      final series4 = buildGrowthChartSeries(entries, selectedWeeks: 4);
      final series8 = buildGrowthChartSeries(entries, selectedWeeks: 8);
      final series12 = buildGrowthChartSeries(entries, selectedWeeks: 12);

      expect(series4.points.map((point) => point.weightGram).toList(), [
        2350,
        2500,
      ]);
      expect(series4.points.map((point) => point.slotIndex).toList(), [0, 3]);

      expect(series8.points.map((point) => point.weightGram).toList(), [
        2200,
        2350,
        2500,
      ]);
      expect(series8.points.map((point) => point.slotIndex).toList(), [
        1,
        4,
        7,
      ]);

      expect(series12.points.map((point) => point.weightGram).toList(), [
        1900,
        1950,
        2050,
        2200,
        2350,
        2500,
      ]);
      expect(series12.points.map((point) => point.slotIndex).toList(), [
        0,
        1,
        2,
        5,
        8,
        11,
      ]);
    });

    test('keeps the latest weight if multiple entries exist in one week', () {
      final entries = [
        _entry('a', DateTime(2026, 3, 1), 2100),
        _entry('b', DateTime(2026, 3, 2), 2140),
        _entry('c', DateTime(2026, 3, 10), 2230),
      ];

      final series = buildGrowthChartSeries(entries, selectedWeeks: 4);

      expect(series.points.length, 2);
      expect(series.points.first.weightGram, 2140);
      expect(series.points.last.weightGram, 2230);
      expect(series.totalGainGram, 90);
      expect(series.elapsedWeeks, 1);
      expect(series.averageWeeklyGainGram, 90);
    });
  });
}

WeightEntry _entry(String id, DateTime measuredAt, int weightGram) {
  return WeightEntry(id: id, measuredAt: measuredAt, weightGram: weightGram);
}
