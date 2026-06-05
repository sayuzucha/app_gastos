import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../domain/entities/expense.dart';
import '../viewmodels/expense_viewmodel.dart';

class ExpenseFormView extends StatefulWidget {
  final bool isEditing;
  const ExpenseFormView({super.key, this.isEditing = false});

  @override
  State<ExpenseFormView> createState() => _ExpenseFormViewState();
}

class _ExpenseFormViewState extends State<ExpenseFormView> {
  final _formKey               = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController      = TextEditingController();
  final _notesController       = TextEditingController();

  String   _selectedCategory = Expense.categories.first;
  DateTime _selectedDate     = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _prefillForm());
    }
  }

  void _prefillForm() {
    final expense = context.read<ExpenseViewModel>().state.selectedExpense;
    if (expense == null) return;
    _descriptionController.text = expense.description;
    _amountController.text      = expense.amount.toStringAsFixed(2);
    _notesController.text       = expense.notes ?? '';
    setState(() {
      _selectedCategory = expense.category;
      _selectedDate     = expense.date;
    });
  }

  double? _parseAmount(String raw) =>
      double.tryParse(raw.replaceAll(',', '.'));

  Expense _buildExpense() {
    final vm = context.read<ExpenseViewModel>();
    return Expense(
      id:          widget.isEditing ? vm.state.selectedExpense?.id : null,
      description: _descriptionController.text.trim(),
      amount:      _parseAmount(_amountController.text)!,
      category:    _selectedCategory,
      date:        _selectedDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final vm      = context.read<ExpenseViewModel>();
    final token   = context.read<AuthViewModel>().state.user?.token ?? '';
    final expense = _buildExpense();

    final success = widget.isEditing
        ? await vm.updateExpense(expense: expense, token: token)
        : await vm.createExpense(expense: expense, token: token);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.isEditing
            ? 'Gasto actualizado correctamente'
            : 'Gasto registrado correctamente'),
        backgroundColor: const Color(0xFF1D9E75),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(vm.state.errorMessage ?? 'Ocurrió un error'),
        backgroundColor: Theme.of(context).colorScheme.error,
      ));
      vm.clearError();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<ExpenseViewModel, bool>((vm) => vm.isLoading);
    final theme     = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar gasto' : 'Nuevo gasto'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _descriptionController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    prefixIcon: Icon(Icons.description_outlined),
                    hintText: 'Ej. Comida en restaurante',
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Ingresa una descripción' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto',
                    prefixIcon: Icon(Icons.attach_money_outlined),
                    hintText: '0.00',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Ingresa el monto';
                    final parsed = _parseAmount(v);
                    if (parsed == null || parsed <= 0) return 'Monto no válido';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: Expense.categories
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 16),

                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat("dd 'de' MMMM yyyy", 'es').format(_selectedDate),
                          style: theme.textTheme.bodyLarge,
                        ),
                        const Icon(Icons.arrow_drop_down, color: Color(0xFF6B7280)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    prefixIcon: Icon(Icons.note_outlined),
                    hintText: 'Agrega un comentario...',
                  ),
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: isLoading ? null : _onSave,
                  child: isLoading
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(widget.isEditing ? 'Actualizar gasto' : 'Guardar gasto'),
                ),
                const SizedBox(height: 12),

                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
