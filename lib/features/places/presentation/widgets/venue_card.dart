import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../crowd/presentation/widgets/crowd_now_chip.dart';
import '../../domain/entities/venue.dart';
import '../utils/venue_type_meta.dart';
import 'venue_open_badge.dart';
/// "آخر تحديث من ٣ ساعات"، محسوبة من وقت آخر تقييم.
/// لو مفيش وقت (null) بترجع null والشاشة بتخفي السطر.
String? lastUpdatedLabel(DateTime? lastReviewAt, {DateTime? now}) {
  final ago = timeAgoLabel(lastReviewAt, now: now);
  return ago == null ? null : 'آخر تحديث $ago';
}

class VenueCard extends StatelessWidget {
  final Venue venue;

  /// لما تدوس على الكارد، الشاشة اللي مستخدماه بتحدد تروح فين.
  final VoidCallback? onTap;

  const VenueCard({super.key, required this.venue, this.onTap});

  @override
  Widget build(BuildContext context) {
    final score = venue.score;
    final studyScore = score?.studyScore;
    final updated = lastUpdatedLabel(score?.lastReviewAt);

    return Container(
      width: double.infinity,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PhosphorIcon(
                                  venueTypeIcon(venue.venueType),
                                  size: 15,
                                  color: AppColors.primaryDark,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  venueTypeLabel(venue.venueType),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (venue.hasHours) ...[
                            const SizedBox(width: 8),
                            VenueOpenBadge(status: venue.openStatus),
                          ],
                          const Spacer(),
                          if (studyScore != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PhosphorIcon(
                                    PhosphorIconsRegular.star,
                                    size: 14,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    studyScore.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        venue.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: PhosphorIcon(
                              PhosphorIconsRegular.mapPin,
                              size: 15,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              venue.address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // «زحمة دلوقتي»: الحالة + الرقم، وبتختفي لو المكان
                      // لسه مفيش عليه أي تسجيل.
                      CrowdNowChip(venueId: venue.id),
                      if ((venue.description ?? '').trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          venue.description!.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.6,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      if (score != null && score.reviewsCount > 0) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (score.quietness != null)
                              _ScorePill(
                                icon: PhosphorIconsRegular.speakerSimpleHigh,
                                label: 'هدوء',
                                value: score.quietness!,
                              ),
                            if (score.wifi != null)
                              _ScorePill(
                                icon: PhosphorIconsRegular.wifiHigh,
                                label: 'واي فاي',
                                value: score.wifi!,
                              ),
                            if (score.outlets != null)
                              _ScorePill(
                                icon: PhosphorIconsRegular.plug,
                                label: 'فيش',
                                value: score.outlets!,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (updated != null) ...[
                              Text(
                                updated,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              '${updated != null ? '· ' : ''}${score.reviewsCount} تقييم',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ] else if (venue.scoresUnavailable)
                        // الطلب فشل: شكل مختلف عن "لسه مفيش تقييمات"،
                        // عشان المستخدم ما يفتكرش إن المكان ملوش تقييمات.
                        const Text(
                          'مقدرناش نجيب التقييمات دلوقتي',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.danger,
                          ),
                        )
                      else
                        const Text(
                          'لسه مفيش تقييمات — كن أول واحد يقيّم المكان',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _VenueThumb(venue: venue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VenueThumb extends StatelessWidget {
  final Venue venue;

  const _VenueThumb({required this.venue});

  @override
  Widget build(BuildContext context) {
    final imageUrl = venue.imageUrl;

    return Container(
      width: 76,
      height: 76,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: venueTypeGradient(venue.venueType),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: imageUrl == null
          ? _fallbackIcon()
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              // لو الصورة فشلت تتحمّل، بنرجع للتدرّج والأيقونة.
              errorBuilder: (_, _, _) => _fallbackIcon(),
            ),
    );
  }

  Widget _fallbackIcon() {
    return Center(
      child: PhosphorIcon(
        venueTypeIcon(venue.venueType),
        size: 28,
        color: Colors.white.withOpacity(0.92),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;

  const _ScorePill({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

