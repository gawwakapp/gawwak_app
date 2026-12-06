import '../entities/app_user.dart';
import '../entities/auth_change.dart';

abstract class AuthRepository {
  // إنشاء حساب جديد بالبريد والاسم.
  // بترجع null لو الحساب اتعمل بس مستني تأكيد الإيميل (لسه مفيش session)،
  // وبترجع AppUser لو المستخدم دخل على طول.
  Future<AppUser?> signUpWithEmail({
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
  // نسيت كلمة المرور
  Future<void> sendPasswordResetEmail(String email);
  // تحديث كلمة المرور
  Future<void> updatePassword(String newPassword);
  // الحصول على المستخدم الحالي (لو مسجل دخول)
  Future<AppUser?> getCurrentUser();

  // كل تغيير في حالة تسجيل الدخول: دخول، خروج، تجديد توكن، لينك استعادة.
  // الراوتر والواجهة بيعتمدوا عليها عشان مفيش حد يفضل فاكر إنه مسجل دخول
  // والـ session خلصت.
  Stream<AuthChange> watchAuthChanges();

  // إعادة إرسال إيميل تأكيد الحساب.
  Future<void> resendConfirmationEmail(String email);
}