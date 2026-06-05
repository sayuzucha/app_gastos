import '../entities/user.dart';

/// Contrato del repositorio de autenticación.
/// El dominio solo conoce esta abstracción — nunca la implementación concreta.
abstract class AuthRepository {
  Future<User> login({required String email, required String password});

  Future<User> register({
    required String name,
    required String email,
    required String password,
  });
}
