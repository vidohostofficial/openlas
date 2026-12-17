/// The signed-in person, as the rest of the app sees them.
class AuthUser {
  const AuthUser({required this.id, required this.isGuest, this.email});

  final String id;
  final String? email;
  final bool isGuest;

  @override
  bool operator ==(Object other) =>
      other is AuthUser &&
      other.id == id &&
      other.email == email &&
      other.isGuest == isGuest;

  @override
  int get hashCode => Object.hash(id, email, isGuest);
}
