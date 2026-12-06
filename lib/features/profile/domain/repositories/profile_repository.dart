/// العمليات اللي شاشة «حسابي» محتاجاها.
abstract class ProfileRepository {
  /// عدد التقييمات اللي المستخدم الحالي كتبها.
  Future<int> countMyReviews();

  /// بيحفظ الاسم الجديد في مكانين:
  /// public.users.display_name (ده اللي أي حد تاني بيشوفه في التعليقات)،
  /// و user_metadata في الـ auth (ده اللي التطبيق نفسه بيعرضه في الترحيب).
  /// بيرمي استثناء لو الاسم ماتحفظش في الجدول.
  Future<void> updateDisplayName(String displayName);
}
