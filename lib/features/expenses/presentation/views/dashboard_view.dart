import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../states/expense_state.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../widgets/expense_widgets.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadIfNeeded());
  }

  void _loadIfNeeded() {
    final expenseVm = context.read<ExpenseViewModel>();
    final authVm    = context.read<AuthViewModel>();
    if (expenseVm.state.expenses.isEmpty &&
        expenseVm.state.status == ExpenseStatus.idle &&
        authVm.state.user != null) {
      expenseVm.loadExpenses(token: authVm.state.user!.token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseVm = context.watch<ExpenseViewModel>();
    final authVm    = context.watch<AuthViewModel>();
    final theme     = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mis gastos'),
            Text(
              DateFormat('MMMM yyyy', 'es').format(DateTime.now()),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            tooltip: 'Actualizar',
            onPressed: authVm.state.user != null
                ? () => expenseVm.loadExpenses(token: authVm.state.user!.token)
                : null,
          ),
        ],
      ),
      body: expenseVm.isLoading && expenseVm.state.expenses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () =>
                  expenseVm.loadExpenses(token: authVm.state.user?.token ?? ''),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SummaryCards(),
                          const SizedBox(height: 20),
                          if (expenseVm.state.totalByCategory.isNotEmpty) ...[
                            Text('Por categoría', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 12),
                            const CategoryBarChart(),
                            const SizedBox(height: 20),
                          ],
                          Text('Gastos recientes', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 10),
                          const CategoryFilterChips(),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: expenseVm.state.filteredExpenses.isEmpty
                          ? const SizedBox(
                        key: ValueKey('empty'),
                        height: 200,
                        child: ExpenseEmptyState(),
                      )
                          : Column(
                        key: ValueKey(expenseVm.state.filterCategory),
                        children: expenseVm.state.filteredExpenses
                            .map((e) => ExpenseListItem(expense: e))
                            .toList(),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.expenseNew),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo gasto'),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

class _BottomNav extends StatefulWidget {
  const _BottomNav();

  @override
  State<_BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<_BottomNav> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Inicio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          activeIcon: Icon(Icons.bar_chart),
          label: 'Análisis',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
      onTap: (index) {
        setState(() => _currentIndex = index);
        if (index == 2) {
          Navigator.pushNamed(context, AppRoutes.profile);
        }
      },
    );
  }
}
