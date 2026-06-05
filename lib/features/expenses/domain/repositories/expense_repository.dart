import '../entities/expense.dart';

/// Contrato del repositorio de gastos.
/// Define las operaciones CRUD sin importar cómo se implementan.
/// Principio de Inversión de Dependencias (SOLID-D).
abstract class ExpenseRepository {
  /// GET /expenses — Obtiene todos los gastos del usuario autenticado.
  Future<List<Expense>> getExpenses({required String token});

  /// POST /expenses — Crea un nuevo gasto.
  Future<Expense> createExpense({
    required Expense expense,
    required String token,
  });

  /// PUT /expenses/:id — Actualiza un gasto existente.
  Future<Expense> updateExpense({
    required Expense expense,
    required String token,
  });

  /// DELETE /expenses/:id — Elimina un gasto.
  Future<void> deleteExpense({required int id, required String token});
}
