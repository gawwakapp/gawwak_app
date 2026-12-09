import 'package:flutter/foundation.dart';

import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_hours.dart';
import '../../domain/repositories/venues_repository.dart';
import '../data_sources/venues_remote_data_source.dart';

/// بيحوّل صفوف Supabase لكيانات التطبيق، وبيجمّع الأماكن مع متوسطاتها.
class VenuesRepositoryImpl implements VenuesRepository {
  final VenuesRemoteDataSource remoteDataSource;

  VenuesRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Venue>> getVenues({
    String? type,
    String? search,
    String? searchType,
  }) async {
    final rows = await remoteDataSource.fetchVenues(
      type: type,
      search: search,
      searchType: searchType,
    );

    final ids = rows
        .map((row) => row['id'] as String?)
        .whereType<String>()
        .toList();
    final scores = await _scoresOrEmpty(ids);
    final hours = await _hoursOrEmpty(ids);

    return rows
        .map((row) => _venueFromMap(
              row,
              scores.byVenue[row['id'] as String?],
              hours[row['id'] as String?] ?? const [],
              scoresUnavailable: scores.failed,
            ))
        .toList();
  }

  @override
  Future<Venue> getVenueById(String id) async {
    final row = await remoteDataSource.fetchVenueById(id);
    if (row == null) {
      throw Exception('Venue not found');
    }

    final scores = await _scoresOrEmpty([id]);
    final hours = await _hoursOrEmpty([id]);
    return _venueFromMap(
      row,
      scores.byVenue[id],
      hours[id] ?? const [],
      scoresUnavailable: scores.failed,
    );
  }

  /// المتوسطات مش أساسية لعرض القايمة، فلو الـ View مش موجود أو فشل
  /// القايمة بتظهر عادي من غير أرقام بدل ما الشاشة كلها تضرب.
  /// بس بنرجّع معاها [failed] عشان الشاشة تفرّق بين "الطلب فشل"
  /// و"المكان لسه مفيش عليه تقييمات"، بدل ما الاتنين يبقوا نفس الشكل.
  Future<({Map<String, Map<String, dynamic>> byVenue, bool failed})>
      _scoresOrEmpty(List<String> venueIds) async {
    try {
      final scores = await remoteDataSource.fetchScores(venueIds);
      return (byVenue: scores, failed: false);
    } catch (e) {
      debugPrint('Scores unavailable: $e');
      return (byVenue: <String, Map<String, dynamic>>{}, failed: true);
    }
  }

  /// نفس الفكرة للمواعيد: لو الطلب فشل، الأماكن بتظهر من غير بادج
  /// بدل ما الشاشة تضرب.
  Future<Map<String, List<VenueHours>>> _hoursOrEmpty(
    List<String> venueIds,
  ) async {
    try {
      final rows = await remoteDataSource.fetchHours(venueIds);
      return rows.map(
        (venueId, list) => MapEntry(
          venueId,
          list.map(VenueHours.fromJson).toList(),
        ),
      );
    } catch (e) {
      debugPrint('Hours unavailable: $e');
      return {};
    }
  }

  Venue _venueFromMap(
    Map<String, dynamic> map,
    Map<String, dynamic>? scoreRow,
    List<VenueHours> hours, {
    bool scoresUnavailable = false,
  }) {
    return Venue(
      id: map['id'] as String,
      name: (map['name'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      venueType: (map['venue_type'] as String?) ?? '',
      description: map['description'] as String?,
      workingHours: map['working_hours'] as String?,
      score: scoreRow == null ? null : _scoreFromMap(scoreRow),
      imageUrl: _primaryPhotoUrl(map['venue_photos']),
      hours: hours,
      scoresUnavailable: scoresUnavailable,
    );
  }

  /// الصورة الرئيسية لو موجودة، وإلا أول صورة، وإلا null.
  String? _primaryPhotoUrl(dynamic photos) {
    if (photos is! List || photos.isEmpty) return null;

    Map<String, dynamic>? chosen;
    for (final photo in photos) {
      if (photo is! Map<String, dynamic>) continue;
      chosen ??= photo;
      if (photo['is_primary'] == true) {
        chosen = photo;
        break;
      }
    }

    final url = (chosen?['photo_url'] as String?)?.trim();
    return (url == null || url.isEmpty) ? null : url;
  }

  VenueScore _scoreFromMap(Map<String, dynamic> map) {
    final lastReview = map['last_review_at']?.toString();
    final reviewsCount = (map['reviews_count'] as num?)?.toInt() ?? 0;

    return VenueScore(
      quietness: (map['avg_quietness'] as num?)?.toDouble(),
      wifi: (map['avg_wifi'] as num?)?.toDouble(),
      outlets: (map['avg_outlets'] as num?)?.toDouble(),
      reviewsCount: reviewsCount,
      lastReviewAt: lastReview == null ? null : DateTime.tryParse(lastReview),
    );
  }
}


