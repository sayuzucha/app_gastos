import 'package:http/http.dart' as http;

import '../../../core/network/http_client.dart';
import '../data/datasources/profile_remote_datasource.dart';
import '../data/repositories/profile_repository_impl.dart';
import '../domain/usecases/get_profile_usecase.dart';
import '../presentation/viewmodels/profile_viewmodel.dart';

class ProfileDI {
  ProfileDI._();

  static ProfileViewModel buildViewModel() {
    final http.Client httpClient = AppHttpClient.instance;
    final dataSource   = ProfileRemoteDataSource(client: httpClient);
    final repository   = ProfileRepositoryImpl(dataSource: dataSource);
    final getProfile   = GetProfileUseCase(repository);
    return ProfileViewModel(getProfileUseCase: getProfile);
  }
}
