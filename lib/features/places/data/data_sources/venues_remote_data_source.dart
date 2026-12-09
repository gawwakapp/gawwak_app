import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_tables.dart';

/// كل الكلام مع Supabase بتاع الأماكن بيتكتب هنا وبس.
abstract class VenuesRemoteDataSource {
  Future<List<Map<String, dynamic>>> fetchVenues({
    String? type,
    String? search,
    String? searchType,
  });

  Future<Map<String, dynamic>?> fetchVenueById(String id);

  /// صفوف الـ View مفتاحة بـ venue_id عشان الدمج يبقى سريع.
  /// بنجيب الـ View للأماكن اللي هتتعرض بس.
  Future<Map<String, Map<String, dynamic>>> fetchScores(List<String> venueIds);

    /// مواعيد العمل للأماكن اللي هتتعرض، مفتاحة بالـ venue id.
  Future<Map<String, List<Map<String, dynamic>>>> fetchHours(
    List<String> venueIds,
  );
}

class VenuesRemoteDataSourceImpl implements VenuesRemoteDataSource {
  final SupabaseClient supabaseClient;

  VenuesRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<List<Map<String, dynamic>>> fetchVenues({
    String? type,
    String? search,
    String? searchType,
  }) async {
    // بنجيب الأماكن النشطة بس، الـ pending والـ rejected مش بتظهر للتطبيق.
    var query = supabaseClient
        .from(SupabaseTables.venues)
        .select('*, venue_photos(photo_url, is_primary)')
        .eq('status', 'active');

    // فلتر النوع من الشرائح.
    if (type != null && type.isNotEmpty) {
      query = query.eq('venue_type', type);
    }

    final filters = <String>[];

    final term = _cleanSearchTerm(search);
    if (term.isNotEmpty) {
      final pattern = '%$term%';
      filters.add('name.ilike.$pattern');
      filters.add('address.ilike.$pattern');
      filters.add('description.ilike.$pattern');
    }

    // لو اللي اتكتب هو اسم النوع نفسه (كافيه / مكتبة / ورك سبيس)،
    // بنجيب كل أماكن النوع ده حتى لو الاسم مش فيه الكلمة.
    // بس لو نفس النوع متختار من الشريحة أصلاً، الشرط موجود فوق في
    // query.eq('venue_type')، فمش بنكرره تاني في الـor.
    if (searchType != null && searchType.isNotEmpty && searchType != type) {
      filters.add('venue_type.eq.$searchType');
    }

    if (filters.isNotEmpty) {
      query = query.or(filters.join(','));
    }

    final rows = await query.order('name', ascending: true).limit(200);
    return rows;
  }

  @override
  Future<Map<String, dynamic>?> fetchVenueById(String id) async {
    // limit(1) بدل maybeSingle، عشان النوع يبقى واضح في كل إصدارات supabase_flutter.
    final rows = await supabaseClient
        .from(SupabaseTables.venues)
        .select('*, venue_photos(photo_url, is_primary)')
        .eq('id', id)
        .limit(1);

    if (rows.isEmpty) return null;
    return rows.first;
  }

  @override
  Future<Map<String, Map<String, dynamic>>> fetchScores(
    List<String> venueIds,
  ) async {
    if (venueIds.isEmpty) return {};

    final rows = await supabaseClient
        .from(SupabaseTables.scoresView)
        .select()
        .inFilter('venue_id', venueIds);

    final scores = <String, Map<String, dynamic>>{};
    for (final row in rows) {
      final venueId = row['venue_id'] as String?;
      if (venueId != null) {
        scores[venueId] = row;
      }
    }

    // الـ View بيحسب last_review_at من وقت الإنشاء، فالتعديل مش بيحرّكه.
    // بناخد أحدث updated_at من reviews نفسها ونحطه مكانه، عشان "آخر تحديث"
    // يتحرك لما حد يعدّل تقييمه. لو الطلب ده فشل بنسيب قيمة الـ View.
    try {
      final times = await supabaseClient
          .from(SupabaseTables.reviews)
          .select('venue_id, updated_at')
          .inFilter('venue_id', venueIds)
          .order('updated_at', ascending: false)
          .limit(1000);

      final seen = <String>{};
      for (final row in times) {
        final venueId = row['venue_id'] as String?;
        final updatedAt = row['updated_at'];
        // الصفوف مترتبة من الأحدث، فأول صف لكل مكان هو الأحدث.
        if (venueId == null || updatedAt == null || !seen.add(venueId)) {
          continue;
        }
        final current = scores[venueId];
        if (current != null) {
          scores[venueId] = {...current, 'last_review_at': updatedAt};
        }
      }
    } catch (_) {
      // بنكمّل بقيم الـ View زي ما هي.
    }

    return scores;
  }




  @override
  Future<Map<String, List<Map<String, dynamic>>>> fetchHours(
    List<String> venueIds,
  ) async {
    if (venueIds.isEmpty) return {};

    final rows = await supabaseClient
        .from('venue_hours')
        .select('venue_id, day_of_week, opens_at, closes_at')
        .inFilter('venue_id', venueIds);

    final hours = <String, List<Map<String, dynamic>>>{};
    for (final row in rows) {
      final venueId = row['venue_id'] as String?;
      if (venueId == null) continue;
      hours.putIfAbsent(venueId, () => []).add(row);
    }
    return hours;
  }
  /// بنشيل الحروف اللي بتكسر فلتر الـ or في PostgREST،
  /// والـ % و _ لأنهم wildcards في ilike.
  String _cleanSearchTerm(String? search) {
    return (search ?? '')
        .trim()
        .replaceAll(RegExp(r'[,()*"%_]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

}