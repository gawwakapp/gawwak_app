import '../entities/venue.dart';

/// العقد اللي الـ presentation بيتعامل معاه، من غير ما يعرف Supabase.
abstract class VenuesRepository {
  /// قايمة الأماكن النشطة، مع فلترة اختيارية بالنوع أو بالبحث.
  /// [searchType] بيتحدد لما اللي المستخدم كتبه يكون اسم نوع
  /// (كافيه / مكتبة / ورك سبيس)، عشان نجيب كل أماكن النوع ده.
  Future<List<Venue>> getVenues({
    String? type,
    String? search,
    String? searchType,
  });

  /// مكان واحد بمعرّفه، لصفحة المكان.
  Future<Venue> getVenueById(String id);
}