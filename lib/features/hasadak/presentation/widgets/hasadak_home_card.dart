import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/hasadak_week.dart';
import '../hasadak_strings.dart';
import '../providers/hasadak_provider.dart';
import '../utils/hasadak_format.dart';

/// مدخل حصادك في الرئيسية.
///
/// نفس شكل كروت الأماكن اللي تحته بالظبط: نص قطر 20، بوردر borderSubtle،
/// بادينج 16، ونفس صف الأيقونة والعنوان. الفرق الوحيد إنه بجرادينت أخضر
/// (نفس جرادينت زرار custom_button) والخط أبيض، عشان يبان من غير ما
/// يبقى شكل غريب على التطبيق.
class HasadakHomeCard extends ConsumerWidget {
  const HasadakHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekState = ref.watch(hasadakWeekProvider);

    final content = weekState.when(
      loading: () => const _HomeCardBody(
        icon: PhosphorIconsRegular.chartBar,
        title: HasadakStrings.homeCardTitle,
        subtitle: HasadakStrings.homeCardLoading,
      ),
      error: (error, stack) => const _HomeCardBody(
        icon: PhosphorIconsRegular.chartBar,
        title: HasadakStrings.homeCardTitle,
        subtitle: HasadakStrings.homeCardError,
      ),
      data: (week) => _bodyFor(week),
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        // جرادينت الأخضر بنفس اتجاه جرادينت الزرار الأساسي.
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.primaryLight, AppColors.primaryDark],
        ),
        border: Border.all(color: AppColors.primaryDark),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push(AppRoutes.hasadak),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _bodyFor(HasadakWeek week) {
    final running = week.runningSession;
    if (running != null) {
      final name = running.venueName.isEmpty
          ? HasadakStrings.fallbackVenueName
          : running.venueName;
      return _HomeCardBody(
        icon: PhosphorIconsRegular.timer,
        title: HasadakStrings.homeCardRunning,
        subtitle: HasadakStrings.homeCardRunningSubtitle(
          name,
          hasadakClock(running.startedAt),
        ),
      );
    }

    if (week.isEmpty) {
      return const _HomeCardBody(
        icon: PhosphorIconsRegular.chartBar,
        title: HasadakStrings.homeCardTitle,
        subtitle: HasadakStrings.homeCardEmpty,
      );
    }

    return _HomeCardBody(
      icon: PhosphorIconsRegular.chartBar,
      title: HasadakStrings.homeCardTitle,
      subtitle: HasadakStrings.homeCardSummary(
        hasadakDuration(week.totalMinutes),
        week.placeCount,
      ),
    );
  }
}

class _HomeCardBody extends StatelessWidget {
  const _HomeCardBody({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: PhosphorIcon(icon, size: 20, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppTypography.sizeCaption,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.88),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PhosphorIcon(
          PhosphorIconsRegular.caretLeft,
          size: 14,
          color: Colors.white.withOpacity(0.85),
        ),
      ],
    );
  }
}
