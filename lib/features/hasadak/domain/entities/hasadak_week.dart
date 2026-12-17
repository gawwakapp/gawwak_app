import 'study_session.dart';

/// أقل مدة تتسجل. أقل من دقيقة بنعتبرها قعدة قصيرة ومش بنسجلها،
/// عشان الأرقام تفضل معناها حقيقي.
const int kHasadakMinSessionMinutes = 1;

/// الأسبوع في مصر بيبدأ السبت.
/// الثابت ده هو المكان الوحيد اللي فيه، وكل حسابات الأسبوع بتقرا منه.
const int kHasadakWeekStartsOn = DateTime.saturday;

/// بداية الأسبوع اللي فيه [moment] (الساعة 12 بالليل).
DateTime hasadakWeekStart(DateTime moment) {
  final day = DateTime(moment.year, moment.month, moment.day);
  // في Dart: الاتنين = 1 ... الحد = 7، فالساعت اللي فاتت من السبت بتطلع 0..6.
  final daysSinceStart = (day.weekday - kHasadakWeekStartsOn) % 7;
  return DateTime(day.year, day.month, day.day - daysSinceStart);
}

/// بنشيل/بنزوّد أيام بالتاريخ نفسه مش بالـ Duration،
/// عشان التوقيت الصيفي ما يزحلقش الساعة.
DateTime hasadakShiftDays(DateTime day, int days) {
  return DateTime(day.year, day.month, day.day + days);
}

/// أكتر مكان قعدت فيه في الأسبوع.
class HarvestPlace {
  const HarvestPlace({
    required this.venueId,
    required this.name,
    required this.venueType,
    required this.minutes,
  });

  final String venueId;
  final String name;
  final String venueType;
  final int minutes;
}

/// ملخص أسبوع واحد: المجموع، توزيعه على الأيام، المكان المفضل، والسلسلة.
/// الحساب كله هنا ومكانش في الشاشة، عشان يبقى قابل للاختبار لوحده.
class HasadakWeek {
  const HasadakWeek({
    required this.weekStart,
    required this.totalMinutes,
    required this.previousWeekMinutes,
    required this.dayMinutes,
    required this.todayIndex,
    required this.sessions,
    required this.placeCount,
    required this.streakWeeks,
    this.favouritePlace,
    this.runningSession,
  });

  /// أول يوم في الأسبوع (السبت)، الساعة 12 بالليل.
  final DateTime weekStart;

  final int totalMinutes;
  final int previousWeekMinutes;

  /// 7 قيم: من السبت للجمعة.
  final List<int> dayMinutes;

  /// مكان النهاردة في [dayMinutes] (0 = السبت).
  final int todayIndex;

  /// قعدات الأسبوع، الأحدث الأول.
  final List<StudySession> sessions;

  /// عدد الأماكن المختلفة اللي قعدت فيها الأسبوع ده.
  final int placeCount;

  /// أسابيع ورا بعض فيها قعدات.
  final int streakWeeks;

  final HarvestPlace? favouritePlace;

  /// القعدة اللي لسه شغالة، لو فيه واحدة.
  final StudySession? runningSession;

  DateTime get weekEnd => hasadakShiftDays(weekStart, 6);

  bool get isEmpty => totalMinutes <= 0;

  /// الفرق عن الأسبوع اللي فات بالدقايق (سالب لو أقل).
  int get deltaMinutes => totalMinutes - previousWeekMinutes;

  int get maxDayMinutes =>
      dayMinutes.fold<int>(0, (max, value) => value > max ? value : max);
}

/// بيبني ملخص الأسبوع من القعدات.
///
/// [sessions] لازم تشمل الأسبوع الحالي والأسبوع اللي فات على الأقل
/// (والأحسن 12 أسبوع، عشان السلسلة).
HasadakWeek buildHasadakWeek({
  required List<StudySession> sessions,
  required DateTime now,
}) {
  final weekStart = hasadakWeekStart(now);
  final previousStart = hasadakShiftDays(weekStart, -7);

  // دقايق كل يوم في خريطة واحدة، والقعدة اللي بتعدي نص الليل بتتقسّم
  // على اليومين، عشان مجموع الأسبوع يطلع صح.
  final buckets = <DateTime, int>{};
  for (final session in sessions) {
    _spreadMinutes(buckets, session, now);
  }

  int minutesBetween(DateTime from, int days) {
    var total = 0;
    for (var i = 0; i < days; i++) {
      total += buckets[hasadakShiftDays(from, i)] ?? 0;
    }
    return total;
  }

  final dayMinutes = <int>[
    for (var i = 0; i < 7; i++) buckets[hasadakShiftDays(weekStart, i)] ?? 0,
  ];
  final totalMinutes = dayMinutes.fold<int>(0, (sum, value) => sum + value);

  // قعدات الأسبوع: بننسب القعدة لليوم اللي بدأت فيه.
  final weekSessions =
      sessions
          .where((session) => hasadakWeekStart(session.startedAt) == weekStart)
          .toList()
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

  // المكان المفضل: مجموع دقايق كل مكان.
  final minutesByPlace = <String, int>{};
  final firstSessionByPlace = <String, StudySession>{};
  for (final session in weekSessions) {
    minutesByPlace[session.venueId] =
        (minutesByPlace[session.venueId] ?? 0) + session.minutes(now: now);
    firstSessionByPlace[session.venueId] ??= session;
  }

  HarvestPlace? favouritePlace;
  minutesByPlace.forEach((venueId, minutes) {
    final current = favouritePlace;
    if (current != null && current.minutes >= minutes) return;
    final session = firstSessionByPlace[venueId];
    if (session == null) return;
    favouritePlace = HarvestPlace(
      venueId: venueId,
      name: session.venueName,
      venueType: session.venueType,
      minutes: minutes,
    );
  });

  // السلسلة: أسابيع ورا بعض فيها قعدات.
  // لو الأسبوع الحالي لسه مفيهوش حاجة، بنبدأ العد من الأسبوع اللي فات —
  // عشان ما يخسرهاش يوم السبت الصبح.
  var cursor = weekStart;
  if (minutesBetween(cursor, 7) <= 0) {
    cursor = hasadakShiftDays(cursor, -7);
  }
  var streakWeeks = 0;
  while (streakWeeks < 52 && minutesBetween(cursor, 7) > 0) {
    streakWeeks++;
    cursor = hasadakShiftDays(cursor, -7);
  }

  StudySession? runningSession;
  for (final session in sessions) {
    if (!session.isRunning) continue;
    if (runningSession == null || session.startedAt.isAfter(runningSession.startedAt)) {
      runningSession = session;
    }
  }

  final todayIndex = (DateTime(now.year, now.month, now.day).weekday -
          kHasadakWeekStartsOn) %
      7;

  return HasadakWeek(
    weekStart: weekStart,
    totalMinutes: totalMinutes,
    previousWeekMinutes: minutesBetween(previousStart, 7),
    dayMinutes: dayMinutes,
    todayIndex: todayIndex,
    sessions: weekSessions,
    placeCount: minutesByPlace.length,
    streakWeeks: streakWeeks,
    favouritePlace: favouritePlace,
    runningSession: runningSession,
  );
}

/// بتضيف دقايق القعدة على الأيام اللي وقعت فيها.
void _spreadMinutes(
  Map<DateTime, int> buckets,
  StudySession session,
  DateTime now,
) {
  final start = session.startedAt;
  final end = session.endedAt ?? now;
  // ملغية (ended_at = started_at) أو لسه مبدتش: مفيش دقايق.
  if (!end.isAfter(start)) return;

  var cursor = start;
  while (cursor.isBefore(end)) {
    final dayStart = DateTime(cursor.year, cursor.month, cursor.day);
    final nextDay = hasadakShiftDays(dayStart, 1);
    final segmentEnd = end.isBefore(nextDay) ? end : nextDay;
    final minutes = segmentEnd.difference(cursor).inMinutes;
    if (minutes > 0) {
      buckets[dayStart] = (buckets[dayStart] ?? 0) + minutes;
    }
    // حماية: لو الجزء طلع صفر طول، بنخرج بدل ما نلف على الفاضي.
    if (!segmentEnd.isAfter(cursor)) break;
    cursor = segmentEnd;
  }
}
