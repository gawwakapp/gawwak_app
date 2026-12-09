import '../../domain/entities/venue.dart';

/// حالة المكان كما هي من التقييمات الفعلية، مش كلام ثابت.
enum VenueStatusTone { good, bad, neutral, none }

class VenueStatus {
  final String text;
  final VenueStatusTone tone;

  const VenueStatus(this.text, this.tone);
}

/// التقييم من ١ لـ ٥. القاعدة (من متوسط الهدوء في تقييمات المكان):
/// - مفيش تقييمات أو مفيش درجة هدوء: «لسه مفيش تقييمات»
/// - متوسط الهدوء ٣.٥ أو أكتر: هادي
/// - متوسط الهدوء أقل من ٢.٥: مش هادي
/// - بينهم: «هدوء متوسط»
/// كلمة «دلوقتي» بتتقال بس لو آخر تقييم اتسجل في آخر ٦ ساعات.
/// لو أقدم من كده بنقول «حسب آخر التقييمات»، عشان منقولش عن حاجة قديمة إنها دلوقتي.
const double quietGoodThreshold = 3.5;
const double quietBadThreshold = 2.5;
const Duration freshReviewWindow = Duration(hours: 6);

VenueStatus venueStatus(Venue venue, {DateTime? now}) {
  final score = venue.score;
  final quietness = score?.quietness;

  // طلب التقييمات نفسه فشل: منقولش "لسه مفيش تقييمات"،
  // لأن ده مش كلام صحيح عن المكان، ده خطأ في الاتصال.
  if (score == null && venue.scoresUnavailable) {
    return const VenueStatus('مقدرناش نجيب التقييمات', VenueStatusTone.none);
  }

  if (score == null || score.reviewsCount <= 0 || quietness == null) {
    return const VenueStatus('لسه مفيش تقييمات', VenueStatusTone.none);
  }

  final last = score.lastReviewAt;
  final fresh = last != null &&
      (now ?? DateTime.now()).difference(last.toLocal()).abs() <=
          freshReviewWindow &&
      !last.isAfter((now ?? DateTime.now()).add(const Duration(minutes: 5)));
  final suffix = fresh ? 'دلوقتي' : 'حسب آخر التقييمات';

  if (quietness >= quietGoodThreshold) {
    return VenueStatus('هادي $suffix', VenueStatusTone.good);
  }
  if (quietness < quietBadThreshold) {
    return VenueStatus('مش هادي $suffix', VenueStatusTone.bad);
  }
  return const VenueStatus('هدوء متوسط', VenueStatusTone.neutral);
}


