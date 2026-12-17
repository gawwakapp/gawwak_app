/// أقل عدد إشارات نعرض بعده حكم («فاضي / متوسط / زحمة»).
/// أقل من كده بنقول آخر تسجيل كان إمتى، بدل ما نخمّن.
const int kCrowdMinSignals = 3;

/// حدود الحالة بالنسبة للسعة.
const int kCrowdEmptyMaxPercent = 30;
const int kCrowdMediumMaxPercent = 70;

/// حالة الزحمة في مكان دلوقتي.
enum CrowdState {
  /// أقل من 30% من السعة.
  empty,

  /// من 30% لـ 70%.
  medium,

  /// أكتر من 70%.
  busy,
}

/// «زحمة دلوقتي» لمكان واحد: عدّاد إشارات مجمّع من السيرفر، مش صفوف حد.
class CrowdNow {
  const CrowdNow({
    required this.venueId,
    required this.signals,
    required this.capacity,
    required this.occupancy,
    this.lastSignalAt,
  });

  final String venueId;

  /// عدد الإشارات المحسوبة (حساب واحد = إشارة واحدة لكل مكان).
  final int signals;

  final int capacity;

  /// النسبة من 0 لـ 100.
  final double occupancy;

  /// آخر وقت تسجيل، عشان نقول «آخر تسجيل هنا كان من …».
  final DateTime? lastSignalAt;

  /// هل عندنا إشارات كفاية عشان نحكم؟
  bool get hasVerdict => signals >= kCrowdMinSignals;

  CrowdState get state {
    if (occupancy < kCrowdEmptyMaxPercent) return CrowdState.empty;
    if (occupancy <= kCrowdMediumMaxPercent) return CrowdState.medium;
    return CrowdState.busy;
  }
}
