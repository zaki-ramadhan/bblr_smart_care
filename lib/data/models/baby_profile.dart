class BabyProfile {
  const BabyProfile({
    required this.id,
    required this.name,
    required this.ageDays,
    required this.categoryLabel,
    required this.targetMinGainGram,
    required this.targetMaxGainGram,
  });

  final String id;
  final String name;
  final int ageDays;
  final String categoryLabel;
  final int targetMinGainGram;
  final int targetMaxGainGram;

  String get targetRangeLabel =>
      '$targetMinGainGram-$targetMaxGainGram gram/hari';
}
