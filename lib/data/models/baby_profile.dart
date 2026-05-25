class BabyProfile {
  const BabyProfile({
    required this.id,
    required this.name,
    required this.ageDays,
    required this.categoryLabel,
    required this.targetMinGainGram,
    required this.targetMaxGainGram,
  });

  const BabyProfile.empty()
    : id = '',
      name = '',
      ageDays = 0,
      categoryLabel = '',
      targetMinGainGram = 0,
      targetMaxGainGram = 0;

  final String id;
  final String name;
  final int ageDays;
  final String categoryLabel;
  final int targetMinGainGram;
  final int targetMaxGainGram;

  bool get hasIdentity => id.isNotEmpty && name.isNotEmpty;

  String get targetRangeLabel =>
      hasIdentity && targetMinGainGram > 0 && targetMaxGainGram > 0
      ? '$targetMinGainGram-$targetMaxGainGram gram/minggu'
      : '-';
}
