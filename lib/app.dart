import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/di/app_di.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/views/login_view.dart';
import 'features/auth/presentation/views/register_view.dart';
import 'features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'features/expenses/presentation/views/dashboard_view.dart';
import 'features/expenses/presentation/views/expense_detail_view.dart';
import 'features/expenses/presentation/views/expense_form_view.dart';
import 'features/expenses/presentation/viewmodels/expense_viewmodel.dart';
import 'features/profile/presentation/views/profile_view.dart';
import 'features/profile/presentation/viewmodels/profile_viewmodel.dart';

class GastosApp extends StatelessWidget {
  const GastosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(value: AppDI.authViewModel),
        ChangeNotifierProvider<ExpenseViewModel>.value(value: AppDI.expenseViewModel),
        ChangeNotifierProvider<ProfileViewModel>.value(value: AppDI.profileViewModel),
      ],
      child: MaterialApp(
        title: 'Gastos Personales',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        useInheritedMediaQuery: true,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es', 'MX'), Locale('en', 'US')],
        initialRoute: AppRoutes.login,
        routes: {
          AppRoutes.login:         (_) => const LoginView(),
          AppRoutes.register:      (_) => const RegisterView(),
          AppRoutes.dashboard:     (_) => const DashboardView(),
          AppRoutes.expenseNew:    (_) => const ExpenseFormView(),
          AppRoutes.expenseEdit:   (_) => const ExpenseFormView(isEditing: true),
          AppRoutes.expenseDetail: (_) => const ExpenseDetailView(),
          AppRoutes.profile:       (_) => const ProfileView(),
        },
      ),
    );
  }
}