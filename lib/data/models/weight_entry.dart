class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.measuredAt,
    required this.weightGram,
    this.note = '',
  });

  final String id;
  final DateTime measuredAt;
  final int weightGram;
  final String note;
}
