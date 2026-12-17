import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/time_ago.dart';
import '../../domain/entities/crowd_now.dart';
import '../crowd_strings.dart';
import '../providers/crowd_provider.dart';

/// لون الحالة، عشان اللون يقول نفس الكلام اللي مكتوب.
Color crowdStateColor(CrowdState state) {
  switch (state) {
    case CrowdState.empty:
      return AppColors.success;
    case CrowdState.medium:
      return AppColors.warning;
    case CrowdState.busy:
      return AppColors.danger;
  }
}

String crowdStateLabel(CrowdState state) {
  switch (state) {
    case CrowdState.empty:
      return CrowdStrings.empty;
    case CrowdState.medium:
      return CrowdStrings.medium;
    case CrowdState.busy:
      return CrowdStrings.busy;
  }
}

/// شيب الزحمة في كارت المكان: الحالة + الرقم.
///
/// لو لسه مفيش أي تسجيل للمكان، مش بنعرض حاجة خالص — كارت فاضي من
/// الكلام الفاضي أحسن من كارت بيقول «مفيش بيانات» على كل مكان.
class CrowdNowChip extends ConsumerWidget {
  const CrowdNowChip({super.key, required this.venueId});

  final String venueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crowd = ref.watch(crowdNowProvider).value?[venueId];

    if (crowd == null) return const SizedBox.shrink();
    if (crowd.signals <= 0 && crowd.lastSignalAt == null) {
      return const SizedBox.shrink();
    }

    // أقل من 3 إشارات: مفيش حكم، بنقول آخر تسجيل كان إمتى.
    if (!crowd.hasVerdict) {
      final ago = timeAgoLabel(crowd.lastSignalAt);
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
        mainAxisSize: MainAxisSize.min,
          children: [
            const PhosphorIcon(
              PhosphorIconsRegular.clock,
              size: 13,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                ago == null
                    ? CrowdStrings.noSignals
                    : CrowdStrings.lastSignal(ago),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppTypography.sizeMicro,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final color = crowdStateColor(crowd.state);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            // الرقم الأول وبعده الحالة: «5 قاعدين · متوسط».
            Text(
              CrowdStrings.countLabel(crowd.signals),
              style: const TextStyle(
                fontSize: AppTypography.sizeMicro,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 5),
            const Text(
              '·',
              style: TextStyle(
                fontSize: AppTypography.sizeMicro,
                fontWeight: FontWeight.w800,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              crowdStateLabel(crowd.state),
              style: TextStyle(
                fontSize: AppTypography.sizeMicro,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
