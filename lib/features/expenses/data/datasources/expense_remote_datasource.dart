import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../models/expense_model.dart';

/// Fuente de datos remota para gastos.
/// Implementa los 4 métodos HTTP: GET, POST, PUT, DELETE.
/// El [http.Client] se inyecta por constructor (singleton desde main.dart).
class ExpenseRemoteDataSource {
  final http.Client client;

  const ExpenseRemoteDataSource({required this.client});

  // ── Cabeceras comunes ──────────────────────────────────────────────────────
  Map<String, String> _headers(String token) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  // ── GET /expenses ──────────────────────────────────────────────────────────
  /// Obtiene la lista de gastos del usuario autenticado.
  Future<List<ExpenseModel>> getExpenses({required String token}) async {
    final response = await client.get(
      Uri.parse(ApiConstants.expenses),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Error al obtener gastos (${response.statusCode})');
    }
  }

  // ── POST /expenses ─────────────────────────────────────────────────────────
  /// Crea un nuevo gasto y retorna el objeto creado con su ID asignado.
  Future<ExpenseModel> createExpense({
    required ExpenseModel expense,
    required String token,
  }) async {
    final response = await client.post(
      Uri.parse(ApiConstants.expenses),
      headers: _headers(token),
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode == 201) {
      return ExpenseModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(json['message'] ?? 'Error al crear gasto');
    }
  }

  // ── PUT /expenses/:id ──────────────────────────────────────────────────────
  /// Actualiza un gasto existente por su ID.
  Future<ExpenseModel> updateExpense({
    required ExpenseModel expense,
    required String token,
  }) async {
    final response = await client.put(
      Uri.parse(ApiConstants.expenseById(expense.id!)),
      headers: _headers(token),
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode == 200) {
      return ExpenseModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(json['message'] ?? 'Error al actualizar gasto');
    }
  }

  // ── DELETE /expenses/:id ───────────────────────────────────────────────────
  /// Elimina un gasto por su ID.
  Future<void> deleteExpense({required int id, required String token}) async {
    final response = await client.delete(
      Uri.parse(ApiConstants.expenseById(id)),
      headers: _headers(token),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar gasto (${response.statusCode})');
    }
  }
}
