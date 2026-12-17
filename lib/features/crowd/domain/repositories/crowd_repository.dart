import '../entities/crowd_now.dart';

/// العقد اللي الواجهة بتتعامل معاه، من غير ما تعرف Supabase.
abstract class CrowdRepository {
  /// زحمة كل الأماكن في طلب واحد، مفتاحة بـ venue id.
  /// السيرفر بيرجّع عدّادات مجمّعة بس، مفيش أي صف لمستخدم تاني.
  Future<Map<String, CrowdNow>> getCrowdNow();
}
