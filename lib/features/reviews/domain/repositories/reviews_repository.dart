import '../entities/review_comment.dart';
import '../entities/venue_review.dart';

/// العقد اللي الـ presentation بيتعامل معاه للتقييمات، من غير ما يعرف Supabase.
abstract class ReviewsRepository {
  /// بيسجّل تقييم المستخدم للمكان، ولو كان قيّمه قبل كده بيحدّث تقييمه.
  Future<void> submitReview(VenueReviewDraft review);

  /// تقييم المستخدم الحالي للمكان ده، أو null لو لسه مقيّمهوش.
  Future<UserReview?> getMyReview(String venueId);

  /// آخر التعليقات على المكان، الأحدث الأول (التقييمات من غير تعليق مش بتيجي).
  Future<List<ReviewComment>> getComments(String venueId);
}
