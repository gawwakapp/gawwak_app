/// تقييم واحد لمكان: تلات أرقام من ١ لـ ٥، وتعليق اختياري.
/// الأرقام دي هي اللي الـ View بيحسب منها المتوسطات.
class VenueReviewDraft {
  final String venueId;
  final String userId;
  final int quietness;
  final int wifi;
  final int outlets;

  /// null = من غير ما نلمس التعليق المحفوظ (أو من غير تعليق في تقييم جديد).
  /// نص فاضي '' = المستخدم مسح تعليقه عن قصد، فبنمسحه.
  /// أي نص تاني = التعليق الجديد.
  final String? comment;

  const VenueReviewDraft({
    required this.venueId,
    required this.userId,
    required this.quietness,
    required this.wifi,
    required this.outlets,
    this.comment,
  });

  /// crowd وseating وlighting مش بنبعتهم خالص: في تقييم جديد بيفضلوا null،
  /// وفي تحديث لتقييم قديم قيمهم القديمة بتفضل زي ما هي من غير ما نلمسها.
  Map<String, dynamic> toMap() {
    final text = comment?.trim();
    return {
      'venue_id': venueId,
      'user_id': userId,
      'quietness': quietness,
      'wifi': wifi,
      'outlets': outlets,
      // بنكتب وقت التعديل بنفسنا في الإضافة والتحديث، من غير ما نعتمد على trigger.
      'updated_at': DateTime.now().toUtc().toIso8601String(),
      // المفتاح مش بيتبعت خالص لو comment = null، فالتحديث مبيمسحش التعليق القديم.
      if (text != null) 'comment': text.isEmpty ? null : text,
    };
  }
}

/// تقييم المستخدم الحالي لمكان، عشان الشيت يفتح وفيه اللي كتبه قبل كده.
class UserReview {
  final int quietness;
  final int wifi;
  final int outlets;
  final String? comment;

  const UserReview({
    required this.quietness,
    required this.wifi,
    required this.outlets,
    this.comment,
  });
}
