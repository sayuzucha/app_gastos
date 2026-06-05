import 'package:http/http.dart' as http;

import '../../../core/network/http_client.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/register_usecase.dart';
import '../presentation/viewmodels/auth_viewmodel.dart';

class AuthDI {
  AuthDI._();

  static AuthViewModel buildViewModel() {
    final http.Client httpClient = AppHttpClient.instance;
    final dataSource   = AuthRemoteDataSource(client: httpClient);
    final repository   = AuthRepositoryImpl(dataSource: dataSource);
    final loginUseCase    = LoginUseCase(repository);
    final registerUseCase = RegisterUseCase(repository);
    return AuthViewModel(
      loginUseCase:    loginUseCase,
      registerUseCase: registerUseCase,
    );
  }
}
