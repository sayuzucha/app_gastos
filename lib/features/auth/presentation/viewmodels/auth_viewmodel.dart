import 'package:flutter/foundation.dart';

import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../states/auth_state.dart';

export '../states/auth_state.dart';

/// ViewModel de autenticación.
/// Coordina la UI con los UseCases — no contiene lógica de negocio propia.
/// Expone un [AuthState] inmutable en lugar de campos sueltos.
class AuthViewModel extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;

  AuthViewModel({
    required this.loginUseCase,
    required this.registerUseCase,
  });

  // ── Estado ──────────────────────────────────────────────────────────────────
  AuthState _state = const AuthState();
  AuthState get state => _state;

  // Shortcuts para que las views no tengan que acceder a _state directamente
  bool get isLoading       => _state.isLoading;
  bool get isAuthenticated => _state.isAuthenticated;

  // ── Acciones ─────────────────────────────────────────────────────────────────

  Future<void> login({required String email, required String password}) async {
    _emit(_state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await loginUseCase(email: email, password: password);
      _emit(_state.copyWith(status: AuthStatus.success, user: user));
    } catch (e) {
      _emit(_state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _emit(_state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await registerUseCase(
        name: name,
        email: email,
        password: password,
      );
      _emit(_state.copyWith(status: AuthStatus.success, user: user));
    } catch (e) {
      _emit(_state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void logout() {
    _emit(const AuthState());
  }

  void clearError() {
    _emit(_state.copyWith(status: AuthStatus.idle, clearError: true));
  }

  // ── Privado ──────────────────────────────────────────────────────────────────
  void _emit(AuthState newState) {
    _state = newState;
    notifyListeners();
  }
}
