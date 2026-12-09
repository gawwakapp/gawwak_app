import 'venue_hours.dart';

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

  /// هل عندنا مواعيد مسجلة للمكان ده؟
  bool get hasHours => hours.isNotEmpty;

  /// مفتوح ولا مقفول دلوقتي، حسب ساعة الموبايل.
  VenueOpenStatus get openStatus => venueOpenStatus(hours);

  /// رابط الصورة الرئيسية من venue_photos، أو null لو مفيش.
  final String? imageUrl;

  /// مواعيد العمل. فاضية لو المكان لسه مالوش مواعيد مسجلة.
  final List<VenueHours> hours;

  /// true لما طلب متوسطات التقييمات نفسه يفشل.
  /// ده مش زي "المكان ملوش تقييمات": الأولى مشكلة في الشبكة،
  /// والتانية معلومة عن المكان، والشاشة لازم تفرّق بينهم.
  final bool scoresUnavailable;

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
    this.hours = const [],
    this.scoresUnavailable = false,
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

  /// درجة الترتيب في "أحسن الأماكن": نفس المتوسط، بس مربوط بعدد التقييمات.
  /// المعادلة: (عدد التقييمات × المتوسط + الوزن × ٣) ÷ (عدد التقييمات + الوزن)
  /// مكان عليه تقييم واحد بـ٥ بيطلع (1×5 + 5×3) ÷ 6 = 3.3،
  /// ومكان عليه ٢٠ تقييم بـ٤.٥ بيطلع (20×4.5 + 5×3) ÷ 25 = 4.2،
  /// فالتقييم اللي وراه ناس أكتر بيكسب.
  double? get rankedScore {
    final average = studyScore;
    if (average == null || reviewsCount <= 0) return null;
    return (reviewsCount * average + _priorWeight * _priorScore) /
        (reviewsCount + _priorWeight);
  }
}

/// بنحسب لكل مكان كأن عليه [_priorWeight] تقييمات بمتوسط ٣ (نص السلّم).
/// ده اللي بيمنع تقييم واحد إنه يتصدّر القايمة لوحده.
const int _priorWeight = 5;
const double _priorScore = 3;

/// بيرتّب الأماكن من الأعلى تقييمًا للأقل، واللي لسه مفيهاش تقييمات بتروح الآخر.
/// بنستخدمها في "أحسن الأماكن" في الهوم.
List<Venue> topRatedVenues(List<Venue> venues, {int limit = 3}) {
  final sorted = [...venues];
  sorted.sort((a, b) {
    final byScore = (b.score?.rankedScore ?? -1).compareTo(
      a.score?.rankedScore ?? -1,
    );
    if (byScore != 0) return byScore;
    // نفس الدرجة: اللي وراه تقييمات أكتر بيسبق.
    return (b.score?.reviewsCount ?? 0).compareTo(a.score?.reviewsCount ?? 0);
  });
  return sorted.take(limit).toList();
}
