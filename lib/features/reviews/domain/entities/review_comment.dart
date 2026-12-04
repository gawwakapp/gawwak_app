/// رأي واحد في مكان: اسم صاحبه، وقت كتابته، والنص.
/// بنعرض بس التقييمات اللي فيها تعليق.
class ReviewComment {
  final String id;

  /// الاسم من جدول users، ولو مش موجود بنعرض "مستخدم".
  final String authorName;
  final String comment;
  /// وقت آخر تعديل (updated_at)، ولو فاضي وقت الإنشاء.
  final DateTime? postedAt;

  const ReviewComment({
    required this.id,
    required this.authorName,
    required this.comment,
    this.postedAt,
  });
}
