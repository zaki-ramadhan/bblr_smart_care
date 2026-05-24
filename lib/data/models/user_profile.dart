class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    this.role = 'Orang Tua',
  });

  const UserProfile.empty()
      : name = '',
        email = '',
        phone = '',
        role = 'Orang Tua';

  final String name;
  final String email;
  final String phone;
  final String role;

  bool get hasData => name.isNotEmpty && email.isNotEmpty;

  UserProfile copyWith({String? name, String? email, String? phone, String? role}) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
    );
  }
}
