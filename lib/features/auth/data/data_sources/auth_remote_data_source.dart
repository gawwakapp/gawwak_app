import 'package:supabase_flutter/supabase_flutter.dart';
abstract class AuthRemoteDataSource {
  Session? get currentUserSession;

  /// كل أحداث الـ auth من Supabase (دخول، خروج، تجديد توكن، استعادة باسورد).
  Stream<AuthState> get authStateChanges;

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });
  Future<AuthResponse> loginWithEmail({
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> updatePassword(String newPassword);
  Future<void> resendConfirmationEmail(String email);
}


class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient supabaseClient;
  AuthRemoteDataSourceImpl(this.supabaseClient);

  @override
  Session? get currentUserSession => supabaseClient.auth.currentSession;

  @override
  Stream<AuthState> get authStateChanges =>
      supabaseClient.auth.onAuthStateChange;

  @override
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    return await supabaseClient.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName}, // حفظ الاسم في user_metadata
    );
  }

  @override
  Future<AuthResponse> loginWithEmail({
    required String email,
    required String password,
  }) async {
    return await supabaseClient.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    await supabaseClient.auth.signOut();

  }
  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await supabaseClient.auth.resetPasswordForEmail(
      email,
      redirectTo: 'gawwak://reset-password',
    );
  }
  @override
  Future<void> updatePassword(String newPassword) async {
    await supabaseClient.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<void> resendConfirmationEmail(String email) async {
    // نوع الرسالة signup = نفس إيميل تأكيد الحساب اللي بيتبعت أول مرة.
    await supabaseClient.auth.resend(type: OtpType.signup, email: email);
  }
}