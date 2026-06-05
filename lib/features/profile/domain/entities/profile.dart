class Profile {
  final int id;
  final String name;
  final String email;

  const Profile({
    required this.id,
    required this.name,
    required this.email,
  });

  Profile copyWith({int? id, String? name, String? email}) {
    return Profile(
      id:    id    ?? this.id,
      name:  name  ?? this.name,
      email: email ?? this.email,
    );
  }
}
