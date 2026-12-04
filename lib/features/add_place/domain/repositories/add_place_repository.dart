import '../entities/new_venue.dart';

/// عقد إضافة الأماكن (للأدمن بس).
abstract class AddPlaceRepository {
  /// هل المستخدم الحالي أدمن؟ الرد ده للعرض بس، والمنع الحقيقي في Supabase.
  Future<bool> isCurrentUserAdmin();

  /// بيرفع الصورة (لو فيه) ويضيف المكان ويربطهم ببعض.
  Future<void> addVenue(NewVenueDraft draft);
}
