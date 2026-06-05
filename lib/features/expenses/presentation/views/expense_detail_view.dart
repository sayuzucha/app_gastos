import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../widgets/expense_widgets.dart';

class ExpenseDetailView extends StatelessWidget {
  const ExpenseDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm      = context.watch<ExpenseViewModel>();
    final authVm  = context.read<AuthViewModel>();
    final expense = vm.state.selectedExpense;
    final theme   = Theme.of(context);

    if (expense == null) {
      return const Scaffold(body: Center(child: Text('No hay gasto seleccionado')));
    }

    final fmt = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del gasto'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Hero(
                tag: 'expense-icon-${expense.id}',
                child: ExpenseAmountHeader(
                  amount: fmt.format(expense.amount),
                  category: expense.category,
                ),
              ),
              const SizedBox(height: 20),

              Card(
                child: Column(children: [
                  ExpenseDetailRow(
                    icon: Icons.description_outlined,
                    label: 'Descripción',
                    value: expense.description,
                  ),
                  const Divider(height: 1),
                  ExpenseDetailRow(
                    icon: Icons.category_outlined,
                    label: 'Categoría',
                    value: expense.category,
                  ),
                  const Divider(height: 1),
                  ExpenseDetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Fecha',
                    value: DateFormat("dd 'de' MMMM yyyy", 'es').format(expense.date),
                  ),
                  if (expense.notes != null && expense.notes!.isNotEmpty) ...[
                    const Divider(height: 1),
                    ExpenseDetailRow(
                      icon: Icons.note_outlined,
                      label: 'Notas',
                      value: expense.notes!,
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 24),

              Row(children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: vm.isLoading
                        ? null
                        : () => Navigator.pushNamed(context, AppRoutes.expenseEdit),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFCEBEB),
                      foregroundColor: const Color(0xFFA32D2D),
                      elevation: 0,
                    ),
                    onPressed: vm.isLoading
                        ? null
                        : () => _confirmDelete(context, vm, authVm),
                    icon: vm.isLoading
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Color(0xFFA32D2D)))
                        : const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Eliminar'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    ExpenseViewModel vm,
    AuthViewModel authVm,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: const Text(
            '¿Estás seguro de que deseas eliminar este gasto? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFA32D2D)),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await vm.deleteExpense(
                id:    vm.state.selectedExpense!.id!,
                token: authVm.state.user?.token ?? '',
              );
              if (!context.mounted) return;
              if (success) {
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.dashboard, (route) => false);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Gasto eliminado'),
                  backgroundColor: Color(0xFF1D9E75),
                ));
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
