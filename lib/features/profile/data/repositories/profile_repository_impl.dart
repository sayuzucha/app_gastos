import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource dataSource;

  const ProfileRepositoryImpl({required this.dataSource});

  @override
  Future<Profile> getProfile({required String token}) {
    return dataSource.getProfile(token: token);
  }
}
