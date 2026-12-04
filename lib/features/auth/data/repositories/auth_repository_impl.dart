import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await remoteDataSource.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );

    final identities = response.user?.identities;
    if (identities != null && identities.isEmpty) {
      throw Exception('User already registered');
    }

    if (response.user == null) throw Exception('User is null');

    return AppUser(
      id: response.user!.id,
      email: response.user!.email ?? '',
      displayName: response.user!.userMetadata?['display_name'] ?? '',
    );
  }

  @override
  Future<AppUser> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await remoteDataSource.loginWithEmail(
      email: email,
      password: password,
    );

    if (response.user == null) throw Exception('User is null');

    return AppUser(
      id: response.user!.id,
      email: response.user!.email ?? '',
      displayName: response.user!.userMetadata?['display_name'] ?? '',
    );
  }

  @override
  Future<void> logout() async {
    await remoteDataSource.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await remoteDataSource.sendPasswordResetEmail(email);
  }
  @override
  Future<void> updatePassword(String newPassword) async {
    await remoteDataSource.updatePassword(newPassword);
  }
  @override
  Future<AppUser?> getCurrentUser() async {
    final session = remoteDataSource.currentUserSession;
    if (session == null) return null;

    return AppUser(
      id: session.user.id,
      email: session.user.email ?? '',
      displayName: session.user.userMetadata?['display_name'] ?? '',
    );
  }
}
