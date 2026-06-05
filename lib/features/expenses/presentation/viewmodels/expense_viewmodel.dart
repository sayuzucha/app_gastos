import 'package:flutter/foundation.dart';

import '../../domain/entities/expense.dart';
import '../../domain/usecases/expense_usecases.dart';
import '../states/expense_state.dart';

export '../states/expense_state.dart';

/// ViewModel de gastos.
/// Coordina la UI con los UseCases — no calcula ni transforma datos propios.
/// Los cálculos (totales, filtros) viven en [ExpenseState].
class ExpenseViewModel extends ChangeNotifier {
  final GetExpensesUseCase    getExpensesUseCase;
  final CreateExpenseUseCase  createExpenseUseCase;
  final UpdateExpenseUseCase  updateExpenseUseCase;
  final DeleteExpenseUseCase  deleteExpenseUseCase;

  ExpenseViewModel({
    required this.getExpensesUseCase,
    required this.createExpenseUseCase,
    required this.updateExpenseUseCase,
    required this.deleteExpenseUseCase,
  });

  // ── Estado ──────────────────────────────────────────────────────────────────
  ExpenseState _state = const ExpenseState();
  ExpenseState get state => _state;

  bool get isLoading => _state.isLoading;

  // ── Acciones CRUD ────────────────────────────────────────────────────────────

  Future<void> loadExpenses({required String token}) async {
    _emit(_state.copyWith(status: ExpenseStatus.loading, clearError: true));
    try {
      final expenses = await getExpensesUseCase(token: token);
      _emit(_state.copyWith(status: ExpenseStatus.success, expenses: expenses));
    } catch (e) {
      _emit(_state.copyWith(status: ExpenseStatus.error, errorMessage: e.toString()));
    }
  }

  Future<bool> createExpense({required Expense expense, required String token}) async {
    _emit(_state.copyWith(status: ExpenseStatus.loading, clearError: true));
    try {
      final created = await createExpenseUseCase(expense: expense, token: token);
      final updated = [created, ..._state.expenses];
      _emit(_state.copyWith(status: ExpenseStatus.success, expenses: updated));
      return true;
    } catch (e) {
      _emit(_state.copyWith(status: ExpenseStatus.error, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> updateExpense({required Expense expense, required String token}) async {
    _emit(_state.copyWith(status: ExpenseStatus.loading, clearError: true));
    try {
      final updated = await updateExpenseUseCase(expense: expense, token: token);
      final list = _state.expenses.map((e) => e.id == updated.id ? updated : e).toList();
      _emit(_state.copyWith(status: ExpenseStatus.success, expenses: list));
      return true;
    } catch (e) {
      _emit(_state.copyWith(status: ExpenseStatus.error, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> deleteExpense({required int id, required String token}) async {
    _emit(_state.copyWith(status: ExpenseStatus.loading, clearError: true));
    try {
      await deleteExpenseUseCase(id: id, token: token);
      final list = _state.expenses.where((e) => e.id != id).toList();
      _emit(_state.copyWith(status: ExpenseStatus.success, expenses: list));
      return true;
    } catch (e) {
      _emit(_state.copyWith(status: ExpenseStatus.error, errorMessage: e.toString()));
      return false;
    }
  }

  // ── Helpers de UI ────────────────────────────────────────────────────────────

  void selectExpense(Expense expense) {
    _emit(_state.copyWith(selectedExpense: expense));
  }

  void setFilter(String category) {
    _emit(_state.copyWith(filterCategory: category));
  }

  void clearError() {
    _emit(_state.copyWith(status: ExpenseStatus.idle, clearError: true));
  }

  void clearExpenses() {
    _emit(const ExpenseState());
  }

  // ── Privado ──────────────────────────────────────────────────────────────────
  void _emit(ExpenseState newState) {
    _state = newState;
    notifyListeners();
  }
}
