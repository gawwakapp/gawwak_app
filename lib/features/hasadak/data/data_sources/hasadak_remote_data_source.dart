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

  /// بيقفل القعدة.
  Future<void> finishSession(String sessionId);

  /// بيلغي القعدة (ended_at = started_at).
  Future<void> cancelSession(String sessionId);
}

class HasadakRemoteDataSourceImpl implements HasadakRemoteDataSource {
  HasadakRemoteDataSourceImpl(this.supabaseClient);

  final SupabaseClient supabaseClient;

  /// اسم المكان ونوعه بييجوا مع الصف في نفس الطلب،
  /// عشان ما نعملش طلب تاني لكل قعدة.
  static const String _selectWithVenue =
      'id, venue_id, started_at, ended_at, venues(name, venue_type)';

  /// دوال الكتابة في الداتابيز (sql/hasadak_study_sessions.sql).
  /// الكتابة كلها من هنا: الجدول نفسه مالوش صلاحية insert/update للكلاينت.
  static const String _startSessionFunction = 'gawwak_start_session';
  static const String _finishSessionFunction = 'gawwak_finish_session';
  static const String _cancelSessionFunction = 'gawwak_cancel_session';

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
    // السيرفر هو اللي بيتحقق من المسافة: بياخد الموقع، بيقارنه بالمكان،
    // وبيخزّن checkin_verified بس. الإحداثيات نفسها مش بتتخزن في أي جدول،
    // ولا بترجع في أي رد.
    final result = await supabaseClient.rpc(
      _startSessionFunction,
      params: {
        'p_venue_id': venueId,
        'p_lat': latitude,
        'p_lon': longitude,
      },
    );

    final rows = result is List ? result : const [];
    if (rows.isEmpty) {
      throw Exception('Session was not created');
    }
    final row = rows.first;
    if (row is! Map) {
      throw Exception('Session was not created');
    }
    return Map<String, dynamic>.from(row);
  }

  @override
  Future<void> finishSession(String sessionId) async {
    await supabaseClient.rpc(
      _finishSessionFunction,
      params: {'p_session_id': sessionId},
    );
  }

  @override
  Future<void> cancelSession(String sessionId) async {
    await supabaseClient.rpc(
      _cancelSessionFunction,
      params: {'p_session_id': sessionId},
    );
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
