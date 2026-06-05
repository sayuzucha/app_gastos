import 'package:flutter/foundation.dart';

import '../../domain/usecases/get_profile_usecase.dart';
import '../states/profile_state.dart';

export '../states/profile_state.dart';

class ProfileViewModel extends ChangeNotifier {
  final GetProfileUseCase getProfileUseCase;

  ProfileViewModel({required this.getProfileUseCase});

  ProfileState _state = const ProfileState();
  ProfileState get state => _state;

  bool get isLoading => _state.isLoading;

  Future<void> loadProfile({required String token}) async {
    _emit(_state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final profile = await getProfileUseCase(token: token);
      _emit(_state.copyWith(status: ProfileStatus.success, profile: profile));
    } catch (e) {
      _emit(_state.copyWith(status: ProfileStatus.error, errorMessage: e.toString()));
    }
  }

  void clearProfile() {
    _emit(const ProfileState());
  }

  void _emit(ProfileState newState) {
    _state = newState;
    notifyListeners();
  }
}
