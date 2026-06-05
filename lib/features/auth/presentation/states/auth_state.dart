import '../../domain/entities/user.dart';

/// Estados posibles del flujo de autenticación.
enum AuthStatus { idle, loading, success, error }

/// Estado inmutable del ViewModel de autenticación.
/// El ViewModel expone este objeto en lugar de campos sueltos.
class AuthState {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.idle,
    this.user,
    this.errorMessage,
  });

  bool get isLoading      => status == AuthStatus.loading;
  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
