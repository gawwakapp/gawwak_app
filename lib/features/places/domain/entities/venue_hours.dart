// مواعيد عمل الأماكن + منطق «مفتوح دلوقتي».
//
// جدول venue_hours في الداتابيز: صف لكل فترة شغل.
// اليوم المقفول = مفيش صفوف خالص لليوم ده.
// الفترة الليلية بتتخزن بـ closes_at أصغر من opens_at (مثال: 10:00 لـ 02:00).
// الحالة بتتحسب هنا على الموبايل من ساعة الجهاز، ومش متخزنة في الداتابيز.

/// حالة المكان دلوقتي.
enum VenueOpenStatus {
  /// مفتوح دلوقتي.
  open,

  /// مقفول دلوقتي.
  closed,

  /// معندناش مواعيد المكان، فمنعرضش أي حاجة.
  unknown,
}

/// صف واحد من جدول venue_hours.
class VenueHours {
  const VenueHours({
    required this.venueId,
    required this.dayOfWeek,
    required this.opensAt,
    required this.closesAt,
  });

  /// رقم المكان (venues.id).
  final String venueId;

  /// اليوم: 0 = الحد، 1 = الاتنين، ... 6 = السبت.
  final int dayOfWeek;

  /// ساعة الفتح بالدقايق من أول اليوم (10:00 = 600).
  final int opensAt;

  /// ساعة القفل بالدقايق من أول اليوم (02:00 = 120).
  final int closesAt;

  /// بنقرا الصف اللي جاي من Supabase.
  /// opens_at و closes_at بيوصلوا نص زي "10:00:00".
  factory VenueHours.fromJson(Map<String, dynamic> json) {
    return VenueHours(
      venueId: json['venue_id'] as String,
      dayOfWeek: (json['day_of_week'] as num).toInt(),
      opensAt: minutesFromTimeString(json['opens_at'] as String),
      closesAt: minutesFromTimeString(json['closes_at'] as String),
    );
  }

  /// الفترة بتعدي نص الليل (القفل أصغر من الفتح).
  /// لو الفتح والقفل نفس الدقيقة، بنعتبرها مفتوحة 24 ساعة.
  bool get crossesMidnight => closesAt <= opensAt;
}

/// "10:30:00" أو "10:30" → 630 دقيقة.
int minutesFromTimeString(String value) {
  final parts = value.split(':');
  final hours = int.parse(parts[0]);
  final minutes = int.parse(parts[1]);
  return hours * 60 + minutes;
}

/// بترجع حالة المكان في وقت معين.
/// لو مبعتتش [at]، بتقارن بساعة الموبايل دلوقتي.
/// الوقت لازم يكون بالتوقيت المحلي (DateTime.now()) مش UTC،
/// عشان التوقيت الصيفي ما يلخبطش الحساب.
VenueOpenStatus venueOpenStatus(List<VenueHours> hours, {DateTime? at}) {
  // مفيش مواعيد = مش عارفين. مش "مقفول"، عشان ما نكتبش حاجة غلط.
  if (hours.isEmpty) return VenueOpenStatus.unknown;

  final now = at ?? DateTime.now();

  // في Dart: الاتنين = 1 ... الحد = 7، فـ % 7 بيخلي الحد = 0 زي الداتابيز.
  final today = now.weekday % 7;
  final minutes = now.hour * 60 + now.minute;

  for (final period in hours) {
    if (_isOpenAt(period, today, minutes)) return VenueOpenStatus.open;
  }
  return VenueOpenStatus.closed;
}

/// هل الفترة دي شغالة في اللحظة دي؟
bool _isOpenAt(VenueHours period, int today, int minutes) {
  // فترة النهاردة اللي بدأت خلاص.
  if (period.dayOfWeek == today && minutes >= period.opensAt) {
    // لو مش بتعدي نص الليل، لازم نكون قبل القفل.
    if (!period.crossesMidnight) return minutes < period.closesAt;
    // لو بتعدي نص الليل، أي وقت بعد الفتح = مفتوح لحد آخر اليوم.
    return true;
  }

  // فترة إمبارح الليلية اللي لسه مكمّلة معانا بعد نص الليل.
  final yesterday = (today + 6) % 7;
  if (period.dayOfWeek == yesterday && period.crossesMidnight) {
    return minutes < period.closesAt;
  }

  return false;
}

/// أسماء أيام الأسبوع بنفس ترقيم الداتابيز (0 = الحد).
const List<String> venueDayNames = [
  'الأحد',
  'الاتنين',
  'التلات',
  'الأربع',
  'الخميس',
  'الجمعة',
  'السبت',
];

/// ترتيب العرض في صفحة المكان: الأسبوع في مصر بيبدأ بالسبت.
const List<int> venueWeekOrder = [6, 0, 1, 2, 3, 4, 5];

/// 600 → "10:00 ص"، و120 → "2:00 ص".
String venueTimeLabel(int minutes) {
  final hour = (minutes ~/ 60) % 24;
  final minute = minutes % 60;
  final hour12 = hour % 12 == 0 ? 12 : hour % 12;
  final suffix = hour < 12 ? 'ص' : 'م';
  return '$hour12:${minute.toString().padLeft(2, '0')} $suffix';
}
/// سطور المواعيد اللي بتتعرض في صفحة المكان، من نفس الصفوف اللي
/// البادج بيتحسب منها، عشان الكلام ما يناقضش البادج أبدًا.
///
/// لو الأيام كلها زي بعض، بنطلع سطر واحد بس: «كل يوم: ...».
/// ولو فيه يوم مختلف، بنجمع الأيام اللي زي بعض في سطر واحد كمان.
List<String> weeklyHoursLines(List<VenueHours> hours) {
  final byDay = <int, List<VenueHours>>{};
  for (final period in hours) {
    byDay.putIfAbsent(period.dayOfWeek, () => []).add(period);
  }

  // يوم → الكلام اللي بيتكتب عنه.
  final labels = <int, String>{
    for (final day in venueWeekOrder) day: _dayHoursLabel(byDay[day]),
  };

  // الحالة الأغلب: كل الأيام نفس المواعيد.
  final distinct = labels.values.toSet();
  if (distinct.length == 1) {
    final only = distinct.first;
    return [only == 'مقفول' ? 'مقفول طول الأسبوع' : 'كل يوم: $only'];
  }

  // غير كده: بنمشي على الأسبوع بالترتيب ونجمع كل يومين متتاليين متشابهين.
  final lines = <String>[];
  var index = 0;
  while (index < venueWeekOrder.length) {
    final start = index;
    final label = labels[venueWeekOrder[index]]!;
    while (index + 1 < venueWeekOrder.length &&
        labels[venueWeekOrder[index + 1]] == label) {
      index++;
    }
    final end = index;

    if (start == end) {
      lines.add('${venueDayNames[venueWeekOrder[start]]}: $label');
    } else {
      final from = venueDayNames[venueWeekOrder[start]];
      final to = venueDayNames[venueWeekOrder[end]];
      lines.add('$from - $to: $label');
    }
    index++;
  }
  return lines;
}

/// فترات يوم واحد: "10:00 ص - 2:00 ص (تاني يوم)"، أو "مقفول"،
/// أو "مفتوح 24 ساعة".
String _dayHoursLabel(List<VenueHours>? periods) {
  if (periods == null || periods.isEmpty) return 'مقفول';

  final sorted = [...periods]..sort((a, b) => a.opensAt.compareTo(b.opensAt));
  return sorted.map(_periodLabel).join(' و ');
}

/// فترة واحدة. لو القفل بعد نص الليل، بنقولها صريحة عشان
/// محدش يقرا 2:00 ص إنها 2 الظهر.
String _periodLabel(VenueHours period) {
  if (period.opensAt == period.closesAt) return 'مفتوح 24 ساعة';

  final opens = venueTimeLabel(period.opensAt);
  final closes = venueTimeLabel(period.closesAt);
  final afterMidnight = period.closesAt > 0 && period.closesAt < period.opensAt;

  return afterMidnight
      ? '$opens - $closes (تاني يوم)'
      : '$opens - $closes';
}