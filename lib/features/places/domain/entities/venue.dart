/// المكان زي ما التطبيق محتاجه، من غير أي حاجة خاصة بـ Supabase.
class Venue {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  /// cafe / library / workspace
  final String venueType;
  final String? description;
  final String? workingHours;
  final VenueScore? score;

  /// رابط الصورة الرئيسية من venue_photos، أو null لو مفيش.
  final String? imageUrl;

  const Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.venueType,
    this.description,
    this.workingHours,
    this.score,
    this.imageUrl,
  });

  /// هل المكان عنده تقييمات فعلًا؟ لو لأ، الشاشة بتقول "لسه مفيش تقييمات".
  bool get hasScore => score != null && score!.reviewsCount > 0;
}

/// متوسطات التقييمات اللي جاية من الـ View.
/// التقييم من ٣ حاجات بس: هدوء، واي فاي، فيش.
class VenueScore {
  final double? quietness;
  final double? wifi;
  final double? outlets;
  final int reviewsCount;
  final DateTime? lastReviewAt;

  const VenueScore({
    this.quietness,
    this.wifi,
    this.outlets,
    required this.reviewsCount,
    this.lastReviewAt,
  });

  /// متوسط الحاجات التلاتة اللي بتفرق في المذاكرة والشغل.
  /// دي أبسط معادلة، وأي وزن تاني تحبه يتظبط هنا وبس.
  double? get studyScore {
    final values = [quietness, wifi, outlets].whereType<double>().toList();
    if (values.isEmpty) return null;
    final total = values.reduce((a, b) => a + b);
    return total / values.length;
  }
}

/// بيرتّب الأماكن من الأعلى تقييمًا للأقل، واللي لسه مفيهاش تقييمات بتروح الآخر.
/// بنستخدمها في "أحسن الأماكن" في الهوم.
List<Venue> topRatedVenues(List<Venue> venues, {int limit = 3}) {
  final sorted = [...venues];
  sorted.sort(
    (a, b) => (b.score?.studyScore ?? -1).compareTo(a.score?.studyScore ?? -1),
  );
  return sorted.take(limit).toList();
}