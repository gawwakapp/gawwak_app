import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_tables.dart';

/// كل الكلام مع Supabase بتاع حصادك بيتكتب هنا وبس.
abstract class HasadakRemoteDataSource {
  /// قعدات المستخدم الحالي من [since]، الأحدث الأول.
  Future<List<Map<String, dynamic>>> fetchSessions({required DateTime since});

  /// القعدة المفتوحة، أو null.
  Future<Map<String, dynamic>?> fetchRunningSession();

  /// صف قعدة جديدة، وبيرجع زي ما الداتابيز كتبته.
  Future<Map<String, dynamic>> insertSession(
    String venueId, {
    double? latitude,
    double? longitude,
  });

  /// بيقفل القعدة (أو بيلغيها لو [endedAt] = started_at).
  Future<void> setEndedAt({
    required String sessionId,
    required DateTime endedAt,
  });
}

class HasadakRemoteDataSourceImpl implements HasadakRemoteDataSource {
  HasadakRemoteDataSourceImpl(this.supabaseClient);

  final SupabaseClient supabaseClient;

  /// اسم المكان ونوعه بييجوا مع الصف في نفس الطلب،
  /// عشان ما نعملش طلب تاني لكل قعدة.
  static const String _selectWithVenue =
      'id, venue_id, started_at, ended_at, venues(name, venue_type)';

  @override
  Future<List<Map<String, dynamic>>> fetchSessions({
    required DateTime since,
  }) async {
    final userId = _currentUserId;
    final rows = await supabaseClient
        .from(SupabaseTables.studySessions)
        .select(_selectWithVenue)
        .eq('user_id', userId)
        .gte('started_at', since.toUtc().toIso8601String())
        .order('started_at', ascending: false)
        .limit(500);
    return rows;
  }

  @override
  Future<Map<String, dynamic>?> fetchRunningSession() async {
    final userId = _currentUserId;
    final rows = await supabaseClient
        .from(SupabaseTables.studySessions)
        .select(_selectWithVenue)
        .eq('user_id', userId)
        .isFilter('ended_at', null)
        .order('started_at', ascending: false)
        .limit(1);
    return rows.isEmpty ? null : rows.first;
  }

  @override
  Future<Map<String, dynamic>> insertSession(
    String venueId, {
    double? latitude,
    double? longitude,
  }) async {
    final userId = _currentUserId;
    // موقع التسجيل بيتخزن مع الصف. السيرفر هو اللي بيقرر لو المكان قريب
    // (150 متر)، والتطبيق مش بيعتمد على الرقم ده في أي حساب.
    final rows = await supabaseClient
        .from(SupabaseTables.studySessions)
        .insert({
          'user_id': userId,
          'venue_id': venueId,
          if (latitude != null && longitude != null) ...{
            'checkin_lat': latitude,
            'checkin_lon': longitude,
          },
        })
        .select(_selectWithVenue);
    if (rows.isEmpty) {
      throw Exception('Session was not created');
    }
    return rows.first;
  }

  @override
  Future<void> setEndedAt({
    required String sessionId,
    required DateTime endedAt,
  }) async {
    await supabaseClient
        .from(SupabaseTables.studySessions)
        .update({'ended_at': endedAt.toUtc().toIso8601String()})
        .eq('id', sessionId);
  }

  /// المستخدم الحالي من الـ session نفسها، زي ما بنعمل في التقييمات.
  String get _currentUserId {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('No signed-in user');
    }
    return userId;
  }
}
