import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_error.dart';
import '../models/user_model.dart';

/// Fuente de datos remota para autenticación.
/// Única clase que habla directamente con la API de auth.
class AuthRemoteDataSource {
  final http.Client client;

  const AuthRemoteDataSource({required this.client});

  /// POST /auth/login
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) return UserModel.fromJson(json);
      if (response.statusCode == 401) throw UnauthorizedError(json['message'] ?? 'Credenciales incorrectas');
      throw ServerError(json['message'] ?? 'Error al iniciar sesión');
    } on AppError {
      rethrow;
    } catch (_) {
      throw const NetworkError();
    }
  }

  /// POST /auth/register
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 201) return UserModel.fromJson(json);
      throw ServerError(json['message'] ?? 'Error al registrarse');
    } on AppError {
      rethrow;
    } catch (_) {
      throw const NetworkError();
    }
  }
}
