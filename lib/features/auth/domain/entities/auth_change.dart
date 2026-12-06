import 'app_user.dart';

/// حدث واحد من أحداث تسجيل الدخول، بشكله البسيط اللي الطبقات اللي فوق تفهمه
/// من غير ما تعرف حاجة عن Supabase.
class AuthChange {
  /// المستخدم الحالي، أو null لو مفيش حد مسجل دخول.
  final AppUser? user;

  /// true لما المستخدم يفتح التطبيق من لينك "نسيت كلمة المرور".
  /// ساعتها لازم يروح لشاشة كلمة المرور الجديدة، مش للهوم.
  final bool isPasswordRecovery;

  const AuthChange({this.user, this.isPasswordRecovery = false});
}