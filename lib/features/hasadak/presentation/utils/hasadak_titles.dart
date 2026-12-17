import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../domain/entities/hasadak_week.dart';
import '../../domain/entities/study_session.dart';
import '../hasadak_strings.dart';

/// لقب الأسبوع: الاسم + سبب مختصر + أيقونة.
/// اللقب أسبوعي (بيتحسب من قعدات الأسبوع بس)، فبيرجع كل أسبوع تاني.
class HasadakTitle {
  const HasadakTitle({
    required this.label,
    required this.reason,
    required this.icon,
  });

  final String label;
  final String reason;
  final IconData icon;
}

/// حدود اللقب — كل رقم هنا سطر واحد يتغير لوحده.
const int _nightFromHour = 22; // من 10 بالليل
const int _nightToHour = 4; // لحد 4 الصبح
const int _morningFromHour = 5;
const int _morningToHour = 11;
const int _nightSharePercent = 40;
const int _morningSharePercent = 40;
const int _machineMinutes = 10 * 60; // 10 ساعات
const int _explorerPlaces = 3;

/// بيختار لقب الأسبوع.
///
/// الترتيب مقصود: الوقت اللي بيقعد فيه الأول (لأنه أوضح حاجة عن الشخص)،
/// وبعده الكمية، وبعده التنوع. والأخير دايمًا موجود عشان مفيش أسبوع
/// من غير لقب.
HasadakTitle pickHasadakTitle(HasadakWeek week) {
  if (week.totalMinutes <= 0) {
    return const HasadakTitle(
      label: HasadakStrings.titleEmpty,
      reason: HasadakStrings.titleEmptyReason,
      icon: PhosphorIconsRegular.sparkle,
    );
  }

  final nightMinutes = _minutesInWindow(
    week.sessions,
    fromHour: _nightFromHour,
    toHour: _nightToHour,
    crossesMidnight: true,
  );
  final morningMinutes = _minutesInWindow(
    week.sessions,
    fromHour: _morningFromHour,
    toHour: _morningToHour,
  );

  if (nightMinutes * 100 >= week.totalMinutes * _nightSharePercent) {
    return const HasadakTitle(
      label: HasadakStrings.titleOwl,
      reason: HasadakStrings.titleOwlReason,
      icon: PhosphorIconsRegular.moonStars,
    );
  }

  if (morningMinutes * 100 >= week.totalMinutes * _morningSharePercent) {
    return const HasadakTitle(
      label: HasadakStrings.titleEarly,
      reason: HasadakStrings.titleEarlyReason,
      icon: PhosphorIconsRegular.sunHorizon,
    );
  }

  if (week.totalMinutes >= _machineMinutes) {
    return const HasadakTitle(
      label: HasadakStrings.titleMachine,
      reason: HasadakStrings.titleMachineReason,
      icon: PhosphorIconsRegular.lightning,
    );
  }

  if (week.placeCount >= _explorerPlaces) {
    return const HasadakTitle(
      label: HasadakStrings.titleExplorer,
      reason: HasadakStrings.titleExplorerReason,
      icon: PhosphorIconsRegular.compass,
    );
  }

  return const HasadakTitle(
    label: HasadakStrings.titleSteady,
    reason: HasadakStrings.titleSteadyReason,
    icon: PhosphorIconsRegular.plant,
  );
}

/// دقايق القعدات اللي بدأت في نافذة ساعات معينة.
/// [crossesMidnight] للنافذة الليلية اللي بتعدي نص الليل.
int _minutesInWindow(
  List<StudySession> sessions, {
  required int fromHour,
  required int toHour,
  bool crossesMidnight = false,
}) {
  var total = 0;
  for (final session in sessions) {
    final hour = session.startedAt.hour;
    final inside = crossesMidnight
        ? (hour >= fromHour || hour < toHour)
        : (hour >= fromHour && hour < toHour);
    if (inside) total += session.minutes();
  }
  return total;
}
