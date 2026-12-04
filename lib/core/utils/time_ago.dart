// الوقت النسبي بالعربي المصري، مشتركة بين الفيتشرز.
/// "من ٣ ساعات" وهكذا، محسوبة من وقت معين. لو مفيش وقت (null) بترجع null.
String? timeAgoLabel(DateTime? lastReviewAt, {DateTime? now}) {
  if (lastReviewAt == null) return null;
  final diff = (now ?? DateTime.now()).difference(lastReviewAt);

  if (diff.inMinutes < 1) return 'من لحظات';
  if (diff.inMinutes < 60) return 'من دقايق';

  final hours = diff.inHours;
  if (hours < 24) {
    if (hours == 1) return 'من ساعة';
    if (hours == 2) return 'من ساعتين';
    if (hours <= 10) return 'من $hours ساعات';
    return 'من $hours ساعة';
  }

  final days = diff.inDays;
  if (days < 30) {
    if (days == 1) return 'من يوم';
    if (days == 2) return 'من يومين';
    if (days <= 10) return 'من $days أيام';
    return 'من $days يوم';
  }

  final months = days ~/ 30;
  if (months < 12) {
    if (months == 1) return 'من شهر';
    if (months == 2) return 'من شهرين';
    if (months <= 10) return 'من $months شهور';
    return 'من $months شهر';
  }

  return 'من أكتر من سنة';
}
