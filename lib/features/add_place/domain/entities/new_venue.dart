import 'dart:typed_data';

/// فترة شغل واحدة قبل ما المكان يتحفظ.
/// اليوم: 0 = الحد ... 6 = السبت.
/// الأوقات بالدقايق من أول اليوم: 9:00 ص = 540، 11:00 م = 1380.
typedef DraftPeriod = ({int dayOfWeek, int opensAt, int closesAt});

/// صورة اتختارت من الجهاز ولسه متترفعتش.
class PickedVenueImage {
  final Uint8List bytes;

  /// jpg / png / webp
  final String extension;

  const PickedVenueImage({required this.bytes, required this.extension});

  String get contentType {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}

/// مكان جديد قبل ما يتحفظ. الأدمن بس هو اللي بيعمله.
class NewVenueDraft {
  final String name;

  /// cafe / library / workspace
  final String venueType;
  final String address;
  final double latitude;
  final double longitude;
  final String? description;

  /// مواعيد العمل. فاضية لو الأدمن مدخلهاش، والمكان ساعتها
  /// مالوش بادج «مفتوح».
  final List<DraftPeriod> hours;
  final PickedVenueImage? image;

  const NewVenueDraft({
    required this.name,
    required this.venueType,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.description,
    this.hours = const [],
    this.image,
  });
}

/// نتيجة الإضافة: المكان اتحفظ، أو اتحفظ بس الصورة معلقتش، أو فشل.
enum AddPlaceResult { saved, savedWithoutPhoto, failed }

/// بتترمي لما المكان يتحفظ والصورة تترفع بس ربطها بالمكان يفشل.
class VenuePhotoLinkException implements Exception {
  const VenuePhotoLinkException();
}
