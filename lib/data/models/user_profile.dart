class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    this.role = 'Orang Tua',
    this.birthDate,
  });

  const UserProfile.empty()
      : name = '',
        email = '',
        phone = '',
        role = 'Orang Tua',
        birthDate = null;

  final String name;
  final String email;
  final String phone;
  final String role;
  final DateTime? birthDate;

  bool get hasData => name.isNotEmpty && email.isNotEmpty;

  /// Usia dalam tahun, dihitung dari birthDate ke hari ini.
  int? get age {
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
    String? role,
    DateTime? birthDate,
    bool clearBirthDate = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
    );
  }
}
