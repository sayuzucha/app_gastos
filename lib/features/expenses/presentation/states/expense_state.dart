import '../../domain/entities/expense.dart';

/// Estados posibles de operaciones sobre gastos.
enum ExpenseStatus { idle, loading, success, error }

/// Estado inmutable del ViewModel de gastos.
class ExpenseState {
  final ExpenseStatus status;
  final List<Expense> expenses;
  final Expense? selectedExpense;
  final String? errorMessage;
  final String filterCategory;

  const ExpenseState({
    this.status = ExpenseStatus.idle,
    this.expenses = const [],
    this.selectedExpense,
    this.errorMessage,
    this.filterCategory = 'Todos',
  });

  bool get isLoading => status == ExpenseStatus.loading;

  /// Gastos filtrados por categoría.
  List<Expense> get filteredExpenses {
    if (filterCategory == 'Todos') return expenses;
    return expenses.where((e) => e.category == filterCategory).toList();
  }

  /// Total gastado en el mes actual.
  double get totalThisMonth {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Mapa de totales por categoría, ordenado de mayor a menor.
  Map<String, double> get totalByCategory {
    final map = <String, double>{};
    for (final e in expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  ExpenseState copyWith({
    ExpenseStatus? status,
    List<Expense>? expenses,
    Expense? selectedExpense,
    String? errorMessage,
    String? filterCategory,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return ExpenseState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      selectedExpense: clearSelected ? null : (selectedExpense ?? this.selectedExpense),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      filterCategory: filterCategory ?? this.filterCategory,
    );
  }
}
