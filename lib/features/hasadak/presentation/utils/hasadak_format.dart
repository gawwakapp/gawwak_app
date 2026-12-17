import '../hasadak_strings.dart';

/// أسماء أيام الأسبوع بترتيب حصادك: الأسبوع يبدأ السبت.
const List<String> hasadakDayNames = [
  'السبت',
  'الأحد',
  'الاتنين',
  'التلات',
  'الأربع',
  'الخميس',
  'الجمعة',
];

const List<String> _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String _monthName(int month) {
  final index = (month >= 1 && month <= 12) ? month - 1 : 0;
  return _months[index];
}

/// 760 → «12 ساعة 40 دقيقة».
String hasadakDuration(int minutes) {
  if (minutes <= 0) return HasadakStrings.zeroMinutes;
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest ${HasadakStrings.minuteUnit}';
  if (rest == 0) return '$hours ${HasadakStrings.hourUnit}';
  return '$hours ${HasadakStrings.hourUnit} $rest ${HasadakStrings.minuteUnit}';
}

/// 135 → «2س 15د»، للأسطر اللي فيها مساحة صغيرة.
String hasadakShortDuration(int minutes) {
  if (minutes <= 0) return '0${HasadakStrings.shortMinuteUnit}';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest${HasadakStrings.shortMinuteUnit}';
  if (rest == 0) return '$hours${HasadakStrings.shortHourUnit}';
  return '$hours${HasadakStrings.shortHourUnit} $rest${HasadakStrings.shortMinuteUnit}';
}

/// 7:15 مساءً → «7:15 م»، زي باقي التطبيق.
String hasadakClock(DateTime time) {
  final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.hour < 12 ? 'ص' : 'م';
  return '$hour12:$minute $suffix';
}

/// «النهاردة» / «امبارح» / «12 ديسمبر».
String hasadakDayLabel(DateTime day, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final thatDate = DateTime(day.year, day.month, day.day);
  final diff = todayDate.difference(thatDate).inDays;
  if (diff == 0) return HasadakStrings.today;
  if (diff == 1) return HasadakStrings.yesterday;
  return '${thatDate.day} ${_monthName(thatDate.month)}';
}

/// «12 – 18 ديسمبر»، ولو الأسبوع على شهرين «28 ديسمبر – 3 يناير».
String hasadakDateRange(DateTime start, DateTime end) {
  if (start.month == end.month) {
    return '${start.day} – ${end.day} ${_monthName(start.month)}';
  }
  return '${start.day} ${_monthName(start.month)} – '
      '${end.day} ${_monthName(end.month)}';
}

/// تايمر القعدة الشغالة: «01:24:56».
String hasadakTimer(Duration elapsed) {
  final total = elapsed.inSeconds < 0 ? 0 : elapsed.inSeconds;
  final hours = (total ~/ 3600).toString().padLeft(2, '0');
  final minutes = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
  final seconds = (total % 60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

/// سطر القعدة في «آخر قعداتك»: «النهاردة 7:15 م – 9:30 م».
String hasadakSessionLine(DateTime startedAt, DateTime? endedAt, {DateTime? now}) {
  final day = hasadakDayLabel(startedAt, now: now);
  final from = hasadakClock(startedAt);
  if (endedAt == null) return '$day $from – لسه شغالة';
  return '$day $from – ${hasadakClock(endedAt)}';
}
