import '../entities/app_user.dart';

abstract class AuthRepository {
  // إنشاء حساب جديد بالبريد والاسم
  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  // تسجيل الدخول
  Future<AppUser> loginWithEmail({
    required String email,
    required String password,
  });

  // تسجيل الخروج
  Future<void> logout();
 // نسيت كلم المرور
  Future<void> sendPasswordResetEmail(String email);
  // تحديث كلمة المرور
  Future<void> updatePassword(String newPassword);
  // الحصول على المستخدم الحالي (لو مسجل دخول)
  Future<AppUser?> getCurrentUser();

}