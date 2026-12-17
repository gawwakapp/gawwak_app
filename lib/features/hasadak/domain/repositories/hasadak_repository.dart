import '../entities/study_session.dart';

/// العقد اللي الـ presentation بيتعامل معاه لحصادك، من غير ما يعرف Supabase.
abstract class HasadakRepository {
  /// قعدات المستخدم من [since] لحد دلوقتي، الأحدث الأول.
  Future<List<StudySession>> getSessions({required DateTime since});

  /// القعدة المفتوحة (ended_at = null)، أو null لو مفيش.
  Future<StudySession?> getRunningSession();

  /// بتبدأ قعدة في المكان وبترجّعها.
  /// [latitude] و [longitude] موقع الموبايل وقت التسجيل، وممكن يكونوا null
  /// لو الإذن مرفوض — القعدة بتتسجل عادي، بس مش بتتحسب في «زحمة دلوقتي».
  Future<StudySession> startSession(
    String venueId, {
    double? latitude,
    double? longitude,
  });

  /// بتقفل القعدة في وقت معين.
  Future<void> finishSession(String sessionId, DateTime endedAt);

  /// بتلغي القعدة: ended_at بيبقى نفس started_at، فمدة القعدة صفر
  /// ومش بتتحسب في أي رقم. مش بنمسح الصف عشان ما نحتاجش صلاحية delete.
  Future<void> cancelSession(String sessionId, DateTime startedAt);
}
