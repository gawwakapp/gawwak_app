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
  static const String _hoursTable = 'venue_hours';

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

    // 2) المكان نفسه، وبعده مواعيده. لو أي حاجة فيهم فشلت،
    // بنمسح اللي اتعمل قبل كده عشان مايفضلش مكان ناقص.
    String? createdVenueId;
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
            'status': 'active',
          })
          .select('id');
      createdVenueId = rows.first['id'] as String;

      // 3) المواعيد محتاجة رقم المكان، فبتتحفظ بعده.
      if (draft.hours.isNotEmpty) {
        await supabaseClient.from(_hoursTable).insert([
          for (final period in draft.hours)
            {
              'venue_id': createdVenueId,
              'day_of_week': period.dayOfWeek,
              'opens_at': _timeString(period.opensAt),
              'closes_at': _timeString(period.closesAt),
            },
        ]);
      }
    } catch (_) {
      if (createdVenueId != null) {
        try {
          await supabaseClient
              .from(SupabaseTables.venues)
              .delete()
              .eq('id', createdVenueId);
        } catch (_) {}
      }
      if (photoPath != null) {
        try {
          await supabaseClient.storage.from(_photosBucket).remove([photoPath]);
        } catch (_) {}
      }
      rethrow;
    }

    // 4) ربط الصورة بالمكان في venue_photos.
    if (photoUrl != null) {
      try {
        await supabaseClient.from(SupabaseTables.venuePhotos).insert({
          'venue_id': createdVenueId,
          'photo_url': photoUrl,
          'is_primary': true,
        });
      } catch (_) {
        throw const VenuePhotoLinkException();
      }
    }
  }

  /// 540 → "09:00:00"، عشان عمود time في الداتابيز.
  String _timeString(int minutes) {
    final hours = (minutes ~/ 60).toString().padLeft(2, '0');
    final mins = (minutes % 60).toString().padLeft(2, '0');
    return '$hours:$mins:00';
  }
}
