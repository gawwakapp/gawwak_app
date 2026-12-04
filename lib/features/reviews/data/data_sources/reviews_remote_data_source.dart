import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_tables.dart';
import '../../domain/entities/venue_review.dart';

/// كل الكلام مع Supabase بتاع التقييمات بيتكتب هنا وبس.
abstract class ReviewsRemoteDataSource {
  /// بيكتب التقييم في جدول reviews، ولو المستخدم قيّم المكان قبل كده بيحدّثه.
  Future<void> submitReview(VenueReviewDraft review);

  /// صف تقييم المستخدم الحالي للمكان، أو null.
  Future<Map<String, dynamic>?> fetchMyReview(String venueId);

  /// صفوف التقييمات اللي فيها تعليق لمكان، مع اسم صاحبها من users.
  Future<List<Map<String, dynamic>>> fetchComments(String venueId);
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  final SupabaseClient supabaseClient;

  ReviewsRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<void> submitReview(VenueReviewDraft review) async {
    // بنشوف الأول: في تقييم قديم لنفس المستخدم على نفس المكان؟
    // لو فيه بنحدّثه بدل ما نضيف واحد جديد، عشان مفيش تقييمين لنفس الشخص.
    final existing = await supabaseClient
        .from(SupabaseTables.reviews)
        .select('id')
        .eq('venue_id', review.venueId)
        .eq('user_id', review.userId)
        .limit(1);

    if (existing.isEmpty) {
      await supabaseClient
          .from(SupabaseTables.reviews)
          .insert(review.toMap());
    } else {
      await supabaseClient
          .from(SupabaseTables.reviews)
          .update(review.toMap())
          .eq('id', existing.first['id'] as String);
    }
  }

  @override
  Future<Map<String, dynamic>?> fetchMyReview(String venueId) async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) return null;

    final rows = await supabaseClient
        .from(SupabaseTables.reviews)
        .select('quietness, wifi, outlets, comment')
        .eq('venue_id', venueId)
        .eq('user_id', userId)
        .limit(1);
    return rows.isEmpty ? null : rows.first;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchComments(String venueId) async {
    // users(display_name) join عن طريق الـ foreign key، وusers مقفول
    // بصلاحيات أعمدة: الاسم متاح والإيميل لأ.
    final rows = await supabaseClient
        .from(SupabaseTables.reviews)
        .select('id, comment, created_at, updated_at, users(display_name)')
        .eq('venue_id', venueId)
        .not('comment', 'is', null)
        .order('updated_at', ascending: false)
        .limit(50);
    return rows;
  }
}
