import 'package:http/http.dart' as http;

import '../../../core/network/http_client.dart';
import '../data/datasources/expense_remote_datasource.dart';
import '../data/repositories/expense_repository_impl.dart';
import '../domain/usecases/expense_usecases.dart';
import '../presentation/viewmodels/expense_viewmodel.dart';

class ExpenseDI {
  ExpenseDI._();

  static ExpenseViewModel buildViewModel() {
    final http.Client httpClient = AppHttpClient.instance;
    final dataSource   = ExpenseRemoteDataSource(client: httpClient);
    final repository   = ExpenseRepositoryImpl(dataSource: dataSource);
    return ExpenseViewModel(
      getExpensesUseCase:   GetExpensesUseCase(repository),
      createExpenseUseCase: CreateExpenseUseCase(repository),
      updateExpenseUseCase: UpdateExpenseUseCase(repository),
      deleteExpenseUseCase: DeleteExpenseUseCase(repository),
    );
  }
}
