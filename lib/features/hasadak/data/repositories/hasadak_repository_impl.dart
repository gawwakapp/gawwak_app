import '../../domain/entities/study_session.dart';
import '../../domain/repositories/hasadak_repository.dart';
import '../data_sources/hasadak_remote_data_source.dart';

/// بيحوّل صفوف Supabase لكيانات التطبيق.
class HasadakRepositoryImpl implements HasadakRepository {
  HasadakRepositoryImpl(this.remoteDataSource);

  final HasadakRemoteDataSource remoteDataSource;

  @override
  Future<List<StudySession>> getSessions({required DateTime since}) async {
    final rows = await remoteDataSource.fetchSessions(since: since);
    return rows.map(_sessionFromMap).toList();
  }

  @override
  Future<StudySession?> getRunningSession() async {
    final row = await remoteDataSource.fetchRunningSession();
    return row == null ? null : _sessionFromMap(row);
  }

  @override
  Future<StudySession> startSession(
    String venueId, {
    double? latitude,
    double? longitude,
  }) async {
    final row = await remoteDataSource.insertSession(
      venueId,
      latitude: latitude,
      longitude: longitude,
    );
    return _sessionFromMap(row);
  }

  @override
  Future<void> finishSession(String sessionId) {
    return remoteDataSource.finishSession(sessionId);
  }

  @override
  Future<void> cancelSession(String sessionId) {
    return remoteDataSource.cancelSession(sessionId);
  }

  StudySession _sessionFromMap(Map<String, dynamic> map) {
    // المكان بييجي بشكلين: map جوه الصف من الـ join (في القراءة)،
    // أو أعمدة مسطحة من دالة بدء القعدة. بنقبل الاتنين.
    final venue = map['venues'];
    var venueName = '';
    var venueType = '';
    if (venue is Map) {
      venueName = ((venue['name'] as String?) ?? '').trim();
      venueType = (venue['venue_type'] as String?) ?? '';
    } else {
      venueName = ((map['venue_name'] as String?) ?? '').trim();
      venueType = (map['venue_type'] as String?) ?? '';
    }

    return StudySession(
      id: map['id'].toString(),
      venueId: (map['venue_id'] as String?) ?? '',
      venueName: venueName,
      venueType: venueType,
      // الوقت بييجي UTC من الداتابيز، وبنحوّله للتوقيت المحلي مرة واحدة هنا
      // عشان كل حسابات الأسبوع تبقى بساعة الموبايل.
      startedAt: DateTime.parse(map['started_at'] as String).toLocal(),
      endedAt: map['ended_at'] == null
          ? null
          : DateTime.parse(map['ended_at'] as String).toLocal(),
    );
  }
}
