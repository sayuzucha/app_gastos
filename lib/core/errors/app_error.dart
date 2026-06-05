/// Errores centralizados de la aplicación.
/// En lugar de lanzar Exception genéricas, usamos clases tipadas
/// para poder distinguir el tipo de error en el ViewModel.
abstract class AppError {
  final String message;
  const AppError(this.message);

  @override
  String toString() => message;
}

class NetworkError extends AppError {
  const NetworkError([super.message = 'Error de conexión. Verifica tu internet.']);
}

class UnauthorizedError extends AppError {
  const UnauthorizedError([super.message = 'Sesión expirada. Inicia sesión de nuevo.']);
}

class NotFoundError extends AppError {
  const NotFoundError([super.message = 'Recurso no encontrado.']);
}

class ServerError extends AppError {
  const ServerError([super.message = 'Error en el servidor. Intenta más tarde.']);
}

class ValidationError extends AppError {
  const ValidationError(super.message);
}
