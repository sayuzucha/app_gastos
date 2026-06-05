import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

/// Caso de uso: Obtener todos los gastos del usuario.
class GetExpensesUseCase {
  final ExpenseRepository repository;
  const GetExpensesUseCase(this.repository);

  Future<List<Expense>> call({required String token}) =>
      repository.getExpenses(token: token);
}

/// Caso de uso: Crear un nuevo gasto.
class CreateExpenseUseCase {
  final ExpenseRepository repository;
  const CreateExpenseUseCase(this.repository);

  Future<Expense> call({required Expense expense, required String token}) =>
      repository.createExpense(expense: expense, token: token);
}

/// Caso de uso: Actualizar un gasto existente.
class UpdateExpenseUseCase {
  final ExpenseRepository repository;
  const UpdateExpenseUseCase(this.repository);

  Future<Expense> call({required Expense expense, required String token}) =>
      repository.updateExpense(expense: expense, token: token);
}

/// Caso de uso: Eliminar un gasto por ID.
class DeleteExpenseUseCase {
  final ExpenseRepository repository;
  const DeleteExpenseUseCase(this.repository);

  Future<void> call({required int id, required String token}) =>
      repository.deleteExpense(id: id, token: token);
}
