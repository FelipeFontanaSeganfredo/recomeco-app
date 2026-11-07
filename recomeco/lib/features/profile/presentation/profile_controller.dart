import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';
import 'profile_providers.dart';

/// Executa o salvamento do perfil e expõe o andamento dele.
final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, void>(ProfileController.new);

class ProfileController extends AsyncNotifier<void> {
  ProfileRepository get _repository => ref.read(profileRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<void> save(UserProfile profile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.updateProfile(profile));
  }
}
