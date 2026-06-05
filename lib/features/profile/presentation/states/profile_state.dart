import '../../domain/entities/profile.dart';

enum ProfileStatus { idle, loading, success, error }

class ProfileState {
  final ProfileStatus status;
  final Profile? profile;
  final String? errorMessage;

  const ProfileState({
    this.status = ProfileStatus.idle,
    this.profile,
    this.errorMessage,
  });

  bool get isLoading => status == ProfileStatus.loading;

  ProfileState copyWith({
    ProfileStatus? status,
    Profile? profile,
    String? errorMessage,
    bool clearError = false,
    bool clearProfile = false,
  }) {
    return ProfileState(
      status:       status       ?? this.status,
      profile:      clearProfile ? null : (profile ?? this.profile),
      errorMessage: clearError   ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
