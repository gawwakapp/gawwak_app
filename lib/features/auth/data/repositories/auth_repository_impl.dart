import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/auth_change.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  AuthRepositoryImpl(this.remoteDataSource);

  /// تحويل بيانات Supabase لـ AppUser في مكان واحد،
  /// عشان الشكل يبقى واحد سواء جت من session أو من response.
  AppUser _userFromUser(User user) {
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      displayName: user.userMetadata?['display_name'] ?? '',
    );
  }

  @override
  Future<AppUser?> signUpWithEmail({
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

    // أهم سطر في التسجيل: لو مفيش session، يبقى الحساب مستني تأكيد الإيميل.
    // مش بنرجّع AppUser عشان محدش يفتكر إنه مسجل دخول،
    // وأول طلب محمي مايرجعش 401 من غير ما نفهم ليه.
    final session = response.session;
    if (session == null) return null;

    return _userFromUser(session.user);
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
    // نفس الفحص: مفيش session = مفيش دخول حقيقي.
    if (response.session == null) throw Exception('No session');

    return _userFromUser(response.session!.user);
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

    return _userFromUser(session.user);
  }

  @override
  Stream<AuthChange> watchAuthChanges() {
    return remoteDataSource.authStateChanges.map((state) {
      final session = state.session;
      return AuthChange(
        user: session == null ? null : _userFromUser(session.user),
        isPasswordRecovery: state.event == AuthChangeEvent.passwordRecovery,
      );
    });
  }

  @override
  Future<void> resendConfirmationEmail(String email) async {
    await remoteDataSource.resendConfirmationEmail(email);
  }
}