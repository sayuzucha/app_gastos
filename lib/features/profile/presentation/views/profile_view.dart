import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../expenses/presentation/viewmodels/expense_viewmodel.dart';
import '../widgets/profile_widgets.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm    = context.watch<AuthViewModel>();
    final expenseVm = context.watch<ExpenseViewModel>();
    final theme     = Theme.of(context);
    final user      = authVm.state.user;

    final initials = user != null
        ? user.name.trim().split(' ').take(2).map((w) => w[0]).join().toUpperCase()
        : '?';

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 12),
              ProfileAvatar(initials: initials),
              const SizedBox(height: 12),
              Text(user?.name ?? '', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(user?.email ?? '', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 28),

              Row(children: [
                Expanded(
                  child: ProfileStatCard(
                    label:   'Total gastos',
                    value:   expenseVm.state.expenses.length.toString(),
                    icon:    Icons.receipt_long_outlined,
                    color:   const Color(0xFF185FA5),
                    bgColor: const Color(0xFFE6F1FB),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ProfileStatCard(
                    label:   'Categorías',
                    value:   expenseVm.state.totalByCategory.length.toString(),
                    icon:    Icons.category_outlined,
                    color:   const Color(0xFF1D9E75),
                    bgColor: const Color(0xFFE1F5EE),
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 0.8),
                ),
                child: Column(children: [
                  ProfileInfoRow(
                    icon:  Icons.person_outline,
                    label: 'Nombre',
                    value: user?.name ?? '',
                  ),
                  const Divider(height: 1),
                  ProfileInfoRow(
                    icon:  Icons.email_outlined,
                    label: 'Correo',
                    value: user?.email ?? '',
                  ),
                  const Divider(height: 1),
                  ProfileInfoRow(
                    icon:  Icons.badge_outlined,
                    label: 'ID',
                    value: '#${user?.id ?? ''}',
                  ),
                ]),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFCEBEB),
                    foregroundColor: const Color(0xFFA32D2D),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.logout_outlined),
                  label: const Text('Cerrar sesión'),
                  onPressed: () => _confirmLogout(context, authVm, expenseVm),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(
    BuildContext context,
    AuthViewModel authVm,
    ExpenseViewModel expenseVm,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que quieres salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFA32D2D)),
            onPressed: () {
              Navigator.pop(ctx);
              expenseVm.clearExpenses();
              authVm.logout();
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
            },
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }
}
