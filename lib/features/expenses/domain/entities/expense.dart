/// Entidad de dominio de un gasto.
/// Código Dart puro, sin dependencias externas.
class Expense {
  final int? id;
  final String description;
  final double amount;
  final String category;
  final DateTime date;
  final String? notes;

  const Expense({
    this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
  });

  /// Categorías válidas para un gasto.
  static const List<String> categories = [
    'Comida',
    'Transporte',
    'Salud',
    'Ocio',
    'Educación',
    'Hogar',
    'Ropa',
    'Otros',
  ];

  /// Crea una copia del gasto con algunos campos modificados.
  /// Útil para actualizar sin mutar el objeto original (inmutabilidad).
  Expense copyWith({
    int? id,
    String? description,
    double? amount,
    String? category,
    DateTime? date,
    String? notes,
  }) {
    return Expense(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }
}
