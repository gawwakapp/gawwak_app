import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../domain/entities/hasadak_week.dart';
import '../hasadak_strings.dart';
import '../utils/hasadak_format.dart';

/// كارت الأسبوع: الرقم الكبير + 7 أعمدة للأيام + المقارنة بالأسبوع اللي فات.
class HasadakWeekCard extends StatelessWidget {
  const HasadakWeekCard({super.key, required this.week});

  final HasadakWeek week;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                HasadakStrings.weekLabel,
                style: TextStyle(
                  fontSize: AppTypography.sizeCaption,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                hasadakDateRange(week.weekStart, week.weekEnd),
                style: const TextStyle(
                  fontSize: AppTypography.sizeMicro,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (week.isEmpty) ...[
            const Text(
              HasadakStrings.weekEmpty,
              style: TextStyle(
                fontSize: AppTypography.sizeHeading,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              HasadakStrings.weekEmptyHint,
              style: TextStyle(
                fontSize: AppTypography.sizeCaption,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ] else ...[
            _TotalLabel(minutes: week.totalMinutes),
            const SizedBox(height: 6),
            _DeltaLine(week: week),
          ],
          const SizedBox(height: 18),
          _WeekBars(week: week),
        ],
      ),
    );
  }
}

/// «12 ساعة 40 دقيقة» — الرقم بحجم sizeDisplay والوحدة أصغر.
class _TotalLabel extends StatelessWidget {
  const _TotalLabel({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;

    const unitStyle = TextStyle(
      fontSize: AppTypography.sizeBodySmall,
      fontWeight: FontWeight.w700,
      color: AppColors.textSecondary,
    );

    return Text.rich(
      TextSpan(
        children: [
          if (hours > 0) ...[
            TextSpan(
              text: '$hours',
              style: AppTypography.display,
            ),
            TextSpan(
              text: ' ${HasadakStrings.hourUnit}',
              style: unitStyle,
            ),
          ],
          if (hours > 0 && rest > 0) const TextSpan(text: ' '),
          if (rest > 0) ...[
            TextSpan(
              text: '$rest',
              style: AppTypography.display,
            ),
            TextSpan(
              text: ' ${HasadakStrings.minuteUnit}',
              style: unitStyle,
            ),
          ],
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// المقارنة بالأسبوع اللي فات.
class _DeltaLine extends StatelessWidget {
  const _DeltaLine({required this.week});

  final HasadakWeek week;

  @override
  Widget build(BuildContext context) {
    final delta = week.deltaMinutes;

    if (delta == 0) {
      return const Text(
        HasadakStrings.deltaSame,
        style: TextStyle(
          fontSize: AppTypography.sizeCaption,
          fontWeight: FontWeight.w600,
          color: AppColors.textTertiary,
        ),
      );
    }

    final up = delta > 0;
    final label = up
        ? HasadakStrings.deltaUp(hasadakDuration(delta))
        : HasadakStrings.deltaDown(hasadakDuration(-delta));

    return Row(
      children: [
        if (up) ...[
          const PhosphorIcon(
            PhosphorIconsRegular.trendUp,
            size: 13,
            color: AppColors.success,
          ),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTypography.sizeCaption,
              fontWeight: FontWeight.w700,
              color: up ? AppColors.success : AppColors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}

/// 7 أعمدة: السبت على اليمين. اليوم الحالي بجرادينت، واليوم الفاضي
/// surfaceVariant — مش صفر أحمر، عشان مفيش لوم على حد.
class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.week});

  final HasadakWeek week;

  static const double _maxBarHeight = 84;
  static const double _emptyBarHeight = 8;

  @override
  Widget build(BuildContext context) {
    final maxMinutes = week.maxDayMinutes;

    return SizedBox(
      height: _maxBarHeight + 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < 7; index++)
            Expanded(
              child: _DayBar(
                label: hasadakDayNames[index],
                minutes: week.dayMinutes[index],
                maxMinutes: maxMinutes,
                isToday: index == week.todayIndex,
                maxBarHeight: _maxBarHeight,
                emptyBarHeight: _emptyBarHeight,
              ),
            ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.label,
    required this.minutes,
    required this.maxMinutes,
    required this.isToday,
    required this.maxBarHeight,
    required this.emptyBarHeight,
  });

  final String label;
  final int minutes;
  final int maxMinutes;
  final bool isToday;
  final double maxBarHeight;
  final double emptyBarHeight;

  @override
  Widget build(BuildContext context) {
    final hasMinutes = minutes > 0;
    final ratio = (maxMinutes > 0 && hasMinutes)
        ? (minutes / maxMinutes).clamp(0.12, 1.0)
        : 0.0;
    final height = hasMinutes
        ? (maxBarHeight * ratio).clamp(emptyBarHeight, maxBarHeight)
        : emptyBarHeight;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: hasMinutes
                ? (isToday ? null : AppColors.primary.withOpacity(0.28))
                : AppColors.surfaceVariant,
            gradient: (hasMinutes && isToday)
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primaryLight, AppColors.primaryDark],
                  )
                : null,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: AppTypography.sizeMicro,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            color: isToday ? AppColors.primaryDark : AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}
