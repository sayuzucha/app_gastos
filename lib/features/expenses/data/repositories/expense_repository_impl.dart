import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_remote_datasource.dart';
import '../models/expense_model.dart';

/// Implementación concreta del repositorio de gastos.
/// Adapta los modelos de datos a entidades de dominio y viceversa.
class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseRemoteDataSource dataSource;

  const ExpenseRepositoryImpl({required this.dataSource});

  @override
  Future<List<Expense>> getExpenses({required String token}) async {
    return dataSource.getExpenses(token: token);
  }

  @override
  Future<Expense> createExpense({
    required Expense expense,
    required String token,
  }) async {
    final model = ExpenseModel.fromEntity(expense);
    return dataSource.createExpense(expense: model, token: token);
  }

  @override
  Future<Expense> updateExpense({
    required Expense expense,
    required String token,
  }) async {
    final model = ExpenseModel.fromEntity(expense);
    return dataSource.updateExpense(expense: model, token: token);
  }

  @override
  Future<void> deleteExpense({required int id, required String token}) async {
    return dataSource.deleteExpense(id: id, token: token);
  }
}
