import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_error.dart';
import '../models/profile_model.dart';

class ProfileRemoteDataSource {
  final http.Client client;

  const ProfileRemoteDataSource({required this.client});

  Future<ProfileModel> getProfile({required String token}) async {
    try {
      final response = await client.get(
        Uri.parse(ApiConstants.profile),
        headers: {
          'Content-Type':  'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) return ProfileModel.fromJson(json);
      if (response.statusCode == 401) throw UnauthorizedError(json['message'] ?? 'No autorizado');
      throw ServerError(json['message'] ?? 'Error al cargar perfil');
    } on AppError {
      rethrow;
    } catch (_) {
      throw const NetworkError();
    }
  }
}
