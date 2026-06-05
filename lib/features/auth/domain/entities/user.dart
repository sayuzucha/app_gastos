/// Entidad de dominio del usuario autenticado.
/// Código Dart puro — sin dependencias externas.
class User {
  final int id;
  final String name;
  final String email;
  final String token;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
  });
}
