class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    this.username = '',
    this.role = 'Orang Tua',
    this.ageYears,
    this.ageRecordedAt,
    this.parity = '',
    this.pregnancyInterval = '',
    this.prematureHistory = '',
    this.multiplePregnancyHistory = '',
    this.birthDate,
  });

  const UserProfile.empty()
      : name = '',
        email = '',
        phone = '',
        username = '',
        role = 'Orang Tua',
        ageYears = null,
        ageRecordedAt = null,
        parity = '',
        pregnancyInterval = '',
        prematureHistory = '',
        multiplePregnancyHistory = '',
        birthDate = null;

  final String name;
  final String email;
  final String phone;
  final String username;
  final String role;
  final int? ageYears;
  final DateTime? ageRecordedAt;
  final String parity;
  final String pregnancyInterval;
  final String prematureHistory;
  final String multiplePregnancyHistory;
  // Legacy fallback untuk akun lama yang masih menyimpan tanggal lahir.
  final DateTime? birthDate;

  bool get hasData => name.isNotEmpty;

  int? get age {
    if (ageYears != null) {
      if (ageRecordedAt == null) return ageYears;
      final now = DateTime.now();
      int elapsedYears = now.year - ageRecordedAt!.year;
      if (now.month < ageRecordedAt!.month ||
          (now.month == ageRecordedAt!.month &&
              now.day < ageRecordedAt!.day)) {
        elapsedYears--;
      }
      if (elapsedYears < 0) elapsedYears = 0;
      return ageYears! + elapsedYears;
    }
    if (birthDate == null) return null;
    final today = DateTime.now();
    int years = today.year - birthDate!.year;
    if (today.month < birthDate!.month ||
        (today.month == birthDate!.month && today.day < birthDate!.day)) {
      years--;
    }
    return years;
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? username,
    String? role,
    int? ageYears,
    DateTime? ageRecordedAt,
    String? parity,
    String? pregnancyInterval,
    String? prematureHistory,
    String? multiplePregnancyHistory,
    DateTime? birthDate,
    bool clearAge = false,
    bool clearBirthDate = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      username: username ?? this.username,
      role: role ?? this.role,
      ageYears: clearAge ? null : (ageYears ?? this.ageYears),
      ageRecordedAt: clearAge ? null : (ageRecordedAt ?? this.ageRecordedAt),
      parity: parity ?? this.parity,
      pregnancyInterval: pregnancyInterval ?? this.pregnancyInterval,
      prematureHistory: prematureHistory ?? this.prematureHistory,
      multiplePregnancyHistory:
          multiplePregnancyHistory ?? this.multiplePregnancyHistory,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
    );
  }

  static const List<String> parityOptions = [
    'Belum diisi',
    'Primipara (anak pertama)',
    'Multipara (2-4 anak)',
    'Grandemultipara (≥5 anak)',
  ];

  static const List<String> pregnancyIntervalOptions = [
    'Belum diisi',
    '< 2 tahun',
    '2 - 5 tahun',
    '> 5 tahun',
  ];

  static const List<String> prematureHistoryOptions = [
    'Belum diisi',
    'Tidak pernah',
    'Pernah',
  ];

  static const List<String> multiplePregnancyHistoryOptions = [
    'Belum diisi',
    'Tidak pernah',
    'Pernah (kembar)',
  ];
}
