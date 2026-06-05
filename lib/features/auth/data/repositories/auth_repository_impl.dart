import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementación concreta del repositorio de autenticación.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource dataSource;

  const AuthRepositoryImpl({required this.dataSource});

  @override
  Future<User> login({required String email, required String password}) {
    return dataSource.login(email: email, password: password);
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) {
    return dataSource.register(name: name, email: email, password: password);
  }
}
