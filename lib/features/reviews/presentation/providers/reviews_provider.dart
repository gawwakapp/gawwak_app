import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/supabase_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/data_sources/reviews_remote_data_source.dart';
import '../../data/repositories/reviews_repository_impl.dart';
import '../../domain/entities/review_comment.dart';
import '../../domain/entities/venue_review.dart';
import '../../domain/repositories/reviews_repository.dart';

// 1. Data Source
final reviewsRemoteDataSourceProvider = Provider<ReviewsRemoteDataSource>((
  ref,
) {
  return ReviewsRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// 2. Repository
final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepositoryImpl(ref.watch(reviewsRemoteDataSourceProvider));
});

/// تسجيل تقييم: تحميل، وبعدين نجاح أو خطأ.
class ReviewSubmitNotifier extends StateNotifier<AsyncValue<void>> {
  final ReviewsRepository _repository;

  ReviewSubmitNotifier(this._repository) : super(const AsyncValue.data(null));

  /// بترجع true لو التقييم اتحفظ.
  Future<bool> submit(VenueReviewDraft review) async {
    state = const AsyncValue.loading();
    try {
      await _repository.submitReview(review);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final reviewSubmitProvider =
    StateNotifierProvider<ReviewSubmitNotifier, AsyncValue<void>>((ref) {
  return ReviewSubmitNotifier(ref.watch(reviewsRepositoryProvider));
});

/// تعليقات مكان (الأحدث الأول)، لصفحة المكان.
final venueCommentsProvider =
    FutureProvider.family<List<ReviewComment>, String>((ref, venueId) {
  // بنراقب مين المستخدم الحالي: لما الحساب يتغير القايمة بتتجاب من جديد.
  ref.watch(authNotifierProvider.select((auth) => auth.value?.id));
  return ref.watch(reviewsRepositoryProvider).getComments(venueId);
});
