import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/time_ago.dart';
import '../crowd_strings.dart';
import '../providers/crowd_provider.dart';
import 'crowd_now_chip.dart';

/// كارت الزحمة في صفحة المكان: الرقم + الحالة + نسبة السعة.
class CrowdNowCard extends ConsumerWidget {
  const CrowdNowCard({super.key, required this.venueId});

  final String venueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crowd = ref.watch(crowdNowProvider).value?[venueId];
    final ago = timeAgoLabel(crowd?.lastSignalAt);
    if (crowd == null || crowd.signals <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
        margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                CrowdStrings.detailsTitle,
                style: TextStyle(
                  fontSize: AppTypography.sizeHeading,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (crowd != null && crowd.hasVerdict)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: crowdStateColor(crowd.state).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    crowdStateLabel(crowd.state),
                    style: TextStyle(
                      fontSize: AppTypography.sizeMicro,
                      fontWeight: FontWeight.w800,
                      color: crowdStateColor(crowd.state),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (crowd == null || (!crowd.hasVerdict && crowd.signals <= 0))
            const Text(
              CrowdStrings.noSignals,
              style: TextStyle(
                fontSize: AppTypography.sizeCaption,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            )
          else if (!crowd.hasVerdict)
            Text(
              ago == null
                  ? CrowdStrings.noSignals
                  : CrowdStrings.lastSignal(ago),
              style: const TextStyle(
                fontSize: AppTypography.sizeCaption,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${crowd.signals}',
                  style: const TextStyle(
                    fontSize: AppTypography.sizeDisplay,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    CrowdStrings.signalsOfCapacity(
                      crowd.signals,
                      crowd.capacity,
                    ),
                    style: const TextStyle(
                      fontSize: AppTypography.sizeCaption,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  CrowdStrings.percent(crowd.occupancy.round()),
                  style: TextStyle(
                    fontSize: AppTypography.sizeMicro,
                    fontWeight: FontWeight.w700,
                    color: crowdStateColor(crowd.state),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (crowd.occupancy / 100).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: AppColors.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(
                  crowdStateColor(crowd.state),
                ),
              ),
            ),
            if (ago != null) ...[
              const SizedBox(height: 8),
              Text(
                CrowdStrings.lastSignal(ago),
                style: const TextStyle(
                  fontSize: AppTypography.sizeMicro,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ],
          const SizedBox(height: 10),
          const Text(
            CrowdStrings.signalsHint,
            style: TextStyle(
              fontSize: AppTypography.sizeMicro,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
