import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../domain/entities/hasadak_week.dart';
import '../hasadak_strings.dart';
import '../utils/hasadak_titles.dart';

/// كارت اللقب: لقب الأسبوع + سبب مختصر + السلسلة.
class HasadakTitleCard extends StatelessWidget {
  const HasadakTitleCard({super.key, required this.week});

  final HasadakWeek week;

  /// أقصى عدد شرطات في السلسلة — 5 كفاية عشان تفضل «حاجة لطيفة».
  static const int _maxStreakBars = 5;

  @override
  Widget build(BuildContext context) {
    final title = pickHasadakTitle(week);
    final hasTitle = week.totalMinutes > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            HasadakStrings.titleLabel,
            style: TextStyle(
              fontSize: AppTypography.sizeCaption,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  // accentLime هو لون الهايلايت في التطبيق، فاللقب بيلبسه
                  // بدل ما نخترع لون جديد.
                  color: AppColors.accentLime,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: PhosphorIcon(
                    title.icon,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppTypography.sizeTitle,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title.reason,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: AppTypography.sizeCaption,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasTitle && week.streakWeeks > 0) ...[
            const SizedBox(height: 14),
            Container(height: 1, color: AppColors.borderSubtle),
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < _maxStreakBars; i++) ...[
                  Container(
                    width: 5,
                    height: 14,
                    decoration: BoxDecoration(
                      color: i < week.streakWeeks
                          ? AppColors.primary
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  if (i != _maxStreakBars - 1) const SizedBox(width: 3),
                ],
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    HasadakStrings.streak(week.streakWeeks),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppTypography.sizeCaption,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const PhosphorIcon(
                  PhosphorIconsRegular.fire,
                  size: 16,
                  color: AppColors.accentAmber,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
