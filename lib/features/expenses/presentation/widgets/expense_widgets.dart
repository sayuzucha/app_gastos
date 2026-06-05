import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/app_router.dart';
import '../../domain/entities/expense.dart';
import '../states/expense_state.dart';
import '../viewmodels/expense_viewmodel.dart';

class SummaryCards extends StatelessWidget {
  const SummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select<ExpenseViewModel, ExpenseState>((vm) => vm.state);
    final fmt   = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

    return Row(
      children: [
        Expanded(
          child: MetricCard(
            label: 'Total del mes',
            value: fmt.format(state.totalThisMonth),
            valueColor: const Color(0xFFA32D2D),
            icon: Icons.trending_down_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            label: 'Registros',
            value: state.expenses.length.toString(),
            valueColor: const Color(0xFF185FA5),
            icon: Icons.receipt_long_outlined,
          ),
        ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;

  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: valueColor),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
          ]),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: valueColor)),
        ],
      ),
    );
  }
}

class CategoryBarChart extends StatelessWidget {
  const CategoryBarChart({super.key});

  static const _colors = {
    'Comida'    : Color(0xFF185FA5),
    'Transporte': Color(0xFF1D9E75),
    'Salud'     : Color(0xFFEF9F27),
    'Ocio'      : Color(0xFFD4537E),
    'Educación' : Color(0xFF7F77DD),
    'Hogar'     : Color(0xFFD85A30),
    'Ropa'      : Color(0xFF5DCAA5),
    'Otros'     : Color(0xFF888780),
  };

  @override
  Widget build(BuildContext context) {
    final data  = context.select<ExpenseViewModel, Map<String, double>>(
        (vm) => vm.state.totalByCategory);
    if (data.isEmpty) return const SizedBox.shrink();

    final maxVal = data.values.reduce((a, b) => a > b ? a : b);
    final fmt    = NumberFormat.currency(locale: 'es_MX', symbol: r'$', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 0.8),
      ),
      child: Column(
        children: data.entries.take(5).map((entry) {
          final pct   = maxVal > 0 ? entry.value / maxVal : 0.0;
          final color = _colors[entry.key] ?? const Color(0xFF888780);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              SizedBox(
                width: 80,
                child: Text(entry.key,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    overflow: TextOverflow.ellipsis),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFF3F4F6),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 64,
                child: Text(fmt.format(entry.value),
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF374151), fontWeight: FontWeight.w500),
                    textAlign: TextAlign.right),
              ),
            ]),
          );
        }).toList(),
      ),
    );
  }
}

class CategoryFilterChips extends StatelessWidget {
  const CategoryFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final vm         = context.watch<ExpenseViewModel>();
    final categories = ['Todos', ...Expense.categories];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat        = categories[index];
          final isSelected = vm.state.filterCategory == cat;
          return FilterChip(
            label: Text(cat),
            selected: isSelected,
            onSelected: (_) => vm.setFilter(cat),
            showCheckmark: false,
            selectedColor: const Color(0xFFE6F1FB),
            labelStyle: TextStyle(
              fontSize: 12,
              color: isSelected ? const Color(0xFF0C447C) : const Color(0xFF6B7280),
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            ),
          );
        },
      ),
    );
  }
}

class ExpenseListItem extends StatelessWidget {
  final Expense expense;

  const ExpenseListItem({super.key, required this.expense});

  static const _icons = {
    'Comida'    : Icons.restaurant_outlined,
    'Transporte': Icons.directions_bus_outlined,
    'Salud'     : Icons.favorite_border,
    'Ocio'      : Icons.sports_esports_outlined,
    'Educación' : Icons.school_outlined,
    'Hogar'     : Icons.home_outlined,
    'Ropa'      : Icons.checkroom_outlined,
    'Otros'     : Icons.more_horiz,
  };

  static const _bgColors = {
    'Comida'    : Color(0xFFE6F1FB),
    'Transporte': Color(0xFFEAF3DE),
    'Salud'     : Color(0xFFFAEEDA),
    'Ocio'      : Color(0xFFFBEAF0),
    'Educación' : Color(0xFFEEEDFE),
    'Hogar'     : Color(0xFFFAECE7),
    'Ropa'      : Color(0xFFE1F5EE),
    'Otros'     : Color(0xFFF1EFE8),
  };

  static const _iconColors = {
    'Comida'    : Color(0xFF185FA5),
    'Transporte': Color(0xFF3B6D11),
    'Salud'     : Color(0xFF854F0B),
    'Ocio'      : Color(0xFF993556),
    'Educación' : Color(0xFF3C3489),
    'Hogar'     : Color(0xFF993C1D),
    'Ropa'      : Color(0xFF0F6E56),
    'Otros'     : Color(0xFF5F5E5A),
  };

  @override
  Widget build(BuildContext context) {
    final vm  = context.read<ExpenseViewModel>();
    final fmt = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Hero(
        tag: 'expense-icon-${expense.id}',
        child: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: _bgColors[expense.category] ?? const Color(0xFFF1EFE8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _icons[expense.category] ?? Icons.more_horiz,
            color: _iconColors[expense.category] ?? const Color(0xFF5F5E5A),
            size: 20,
          ),
        ),
      ),
      title: Text(expense.description,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${expense.category} · ${DateFormat('dd MMM', 'es').format(expense.date)}',
        style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('-${fmt.format(expense.amount)}',
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFA32D2D))),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            color: const Color(0xFF185FA5),
            tooltip: 'Editar',
            onPressed: () {
              vm.selectExpense(expense);
              Navigator.pushNamed(context, AppRoutes.expenseEdit);
            },
          ),
        ],
      ),
      onTap: () {
        vm.selectExpense(expense);
        Navigator.pushNamed(context, AppRoutes.expenseDetail);
      },
    );
  }
}

class ExpenseEmptyState extends StatelessWidget {
  const ExpenseEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Sin gastos registrados',
              style: TextStyle(
                  fontSize: 16, color: Colors.grey.shade400, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('Toca el botón + para agregar uno',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}

class ExpenseAmountHeader extends StatelessWidget {
  final String amount;
  final String category;

  const ExpenseAmountHeader({
    super.key,
    required this.amount,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F1FB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: [
        Text(category,
            style: const TextStyle(
                fontSize: 14, color: Color(0xFF185FA5), fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Text(amount,
            style: const TextStyle(
                fontSize: 36, fontWeight: FontWeight.w600, color: Color(0xFF0C447C))),
      ]),
    );
  }
}

class ExpenseDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ExpenseDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Icon(icon, size: 18, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF374151))),
          ]),
        ),
      ]),
    );
  }
}
