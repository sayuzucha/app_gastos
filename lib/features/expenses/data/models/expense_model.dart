import '../../domain/entities/expense.dart';

/// Modelo de datos del gasto con serialización JSON.
class ExpenseModel extends Expense {
  const ExpenseModel({
    super.id,
    required super.description,
    required super.amount,
    required super.category,
    required super.date,
    super.notes,
  });

  /// Construye un [ExpenseModel] desde JSON de la API.
  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as int?,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
    );
  }

  /// Convierte el modelo a JSON para enviar a la API.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'description': description,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String().split('T').first, // Solo la fecha YYYY-MM-DD
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }

  /// Construye desde una entidad de dominio (para crear/actualizar).
  factory ExpenseModel.fromEntity(Expense expense) {
    return ExpenseModel(
      id: expense.id,
      description: expense.description,
      amount: expense.amount,
      category: expense.category,
      date: expense.date,
      notes: expense.notes,
    );
  }
}
