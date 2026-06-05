import 'package:http/http.dart' as http;

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/expenses/data/datasources/expense_remote_datasource.dart';
import '../../features/expenses/data/repositories/expense_repository_impl.dart';
import '../../features/expenses/domain/usecases/expense_usecases.dart';
import '../../features/expenses/presentation/viewmodels/expense_viewmodel.dart';
import '../../features/profile/di/profile_di.dart';
import '../../features/profile/presentation/viewmodels/profile_viewmodel.dart';
import '../network/http_client.dart';

class AppDI {
  AppDI._();

  static late final AuthViewModel authViewModel;
  static late final ExpenseViewModel expenseViewModel;
  static late final ProfileViewModel profileViewModel;

  static void init() {
    final http.Client httpClient = AppHttpClient.instance;

    final authDataSource    = AuthRemoteDataSource(client: httpClient);
    final expenseDataSource = ExpenseRemoteDataSource(client: httpClient);

    final authRepository    = AuthRepositoryImpl(dataSource: authDataSource);
    final expenseRepository = ExpenseRepositoryImpl(dataSource: expenseDataSource);

    final loginUseCase         = LoginUseCase(authRepository);
    final registerUseCase      = RegisterUseCase(authRepository);
    final getExpensesUseCase   = GetExpensesUseCase(expenseRepository);
    final createExpenseUseCase = CreateExpenseUseCase(expenseRepository);
    final updateExpenseUseCase = UpdateExpenseUseCase(expenseRepository);
    final deleteExpenseUseCase = DeleteExpenseUseCase(expenseRepository);

    authViewModel = AuthViewModel(
      loginUseCase: loginUseCase,
      registerUseCase: registerUseCase,
    );
    expenseViewModel = ExpenseViewModel(
      getExpensesUseCase:   getExpensesUseCase,
      createExpenseUseCase: createExpenseUseCase,
      updateExpenseUseCase: updateExpenseUseCase,
      deleteExpenseUseCase: deleteExpenseUseCase,
    );
    profileViewModel = ProfileDI.buildViewModel();
  }
}
