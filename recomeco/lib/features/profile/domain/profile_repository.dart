import '../../auth/domain/app_user.dart';
import 'user_profile.dart';

/// Contrato de acesso ao perfil do usuário.
abstract class ProfileRepository {
  Stream<UserProfile?> watchProfile(String uid);

  Future<void> ensureProfile(AppUser user);

  Future<void> updateProfile(UserProfile profile);
}

/// Nome de exibição padrão derivado dos dados de autenticação.
String defaultDisplayName(AppUser user) {
  final name = user.displayName?.trim() ?? '';
  final email = user.email?.trim() ?? '';
  final emailName = email.isEmpty ? '' : email.split('@').first;
  final fallback = emailName.isEmpty ? 'Usuário' : emailName;
  final displayName = name.isNotEmpty ? name : fallback;

  if (displayName.length <= 100) {
    return displayName;
  }
  return displayName.substring(0, 100);
}
