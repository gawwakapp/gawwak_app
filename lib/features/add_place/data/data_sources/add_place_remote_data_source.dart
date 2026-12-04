import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_tables.dart';
import '../../domain/entities/new_venue.dart';

/// كل الكلام مع Supabase بتاع إضافة الأماكن هنا وبس.
abstract class AddPlaceRemoteDataSource {
  Future<bool> isCurrentUserAdmin();
  Future<void> addVenue(NewVenueDraft draft);
}

class AddPlaceRemoteDataSourceImpl implements AddPlaceRemoteDataSource {
  static const String _adminsTable = 'admins';
  static const String _photosBucket = 'venue-photos';

  final SupabaseClient supabaseClient;

  AddPlaceRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<bool> isCurrentUserAdmin() async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) return false;

    // سياسة الـ RLS بتسمح للمستخدم يقرا صفه هو بس، فلو رجع صف يبقى أدمن.
    final rows = await supabaseClient
        .from(_adminsTable)
        .select('user_id')
        .eq('user_id', userId)
        .limit(1);
    return rows.isNotEmpty;
  }

  @override
  Future<void> addVenue(NewVenueDraft draft) async {
    // 1) الصورة الأول: لو الرفع فشل مفيش مكان بيتحفظ.
    String? photoPath;
    String? photoUrl;
    final image = draft.image;
    if (image != null) {
      photoPath =
          'places/${DateTime.now().millisecondsSinceEpoch}.${image.extension}';
      await supabaseClient.storage
          .from(_photosBucket)
          .uploadBinary(
            photoPath,
            image.bytes,
            fileOptions: FileOptions(contentType: image.contentType),
          );
      photoUrl = supabaseClient.storage
          .from(_photosBucket)
          .getPublicUrl(photoPath);
    }

    // 2) المكان نفسه. لو فشل بنحاول نمسح الصورة اللي اترفعت.
    final String venueId;
    try {
      final rows = await supabaseClient
          .from(SupabaseTables.venues)
          .insert({
            'name': draft.name,
            'venue_type': draft.venueType,
            'address': draft.address,
            'latitude': draft.latitude,
            'longitude': draft.longitude,
            'description': draft.description,
            'working_hours': draft.workingHours,
            'status': 'active',
          })
          .select('id');
      venueId = rows.first['id'] as String;
    } catch (_) {
      if (photoPath != null) {
        try {
          await supabaseClient.storage.from(_photosBucket).remove([photoPath]);
        } catch (_) {}
      }
      rethrow;
    }

    // 3) ربط الصورة بالمكان في venue_photos.
    if (photoUrl != null) {
      try {
        await supabaseClient.from(SupabaseTables.venuePhotos).insert({
          'venue_id': venueId,
          'photo_url': photoUrl,
          'is_primary': true,
        });
      } catch (_) {
        throw const VenuePhotoLinkException();
      }
    }
  }
}
