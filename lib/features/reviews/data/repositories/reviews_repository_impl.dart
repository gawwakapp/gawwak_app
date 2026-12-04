import '../../domain/entities/review_comment.dart';
import '../../domain/entities/venue_review.dart';
import '../../domain/repositories/reviews_repository.dart';
import '../data_sources/reviews_remote_data_source.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  final ReviewsRemoteDataSource remoteDataSource;

  ReviewsRepositoryImpl(this.remoteDataSource);

  @override
  Future<void> submitReview(VenueReviewDraft review) {
    return remoteDataSource.submitReview(review);
  }

  @override
  Future<UserReview?> getMyReview(String venueId) async {
    final row = await remoteDataSource.fetchMyReview(venueId);
    if (row == null) return null;

    int rating(Object? value) => (value is num ? value.toInt() : 3).clamp(1, 5);

    return UserReview(
      quietness: rating(row['quietness']),
      wifi: rating(row['wifi']),
      outlets: rating(row['outlets']),
      comment: row['comment'] as String?,
    );
  }

  @override
  Future<List<ReviewComment>> getComments(String venueId) async {
    final rows = await remoteDataSource.fetchComments(venueId);

    final comments = <ReviewComment>[];
    for (final row in rows) {
      final text = ((row['comment'] as String?) ?? '').trim();
      if (text.isEmpty) continue;

      final user = row['users'];
      final name = user is Map ? (user['display_name'] as String?) : null;
      // وقت التعديل، ولو مش موجود وقت الإنشاء.
      final posted =
          (row['updated_at'] ?? row['created_at'])?.toString();

      comments.add(
        ReviewComment(
          id: row['id'].toString(),
          authorName: (name ?? '').trim().isEmpty ? 'مستخدم' : name!.trim(),
          comment: text,
          postedAt: posted == null ? null : DateTime.tryParse(posted),
        ),
      );
    }
    return comments;
  }
}
