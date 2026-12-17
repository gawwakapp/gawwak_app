import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'venue_open_badge.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/venue.dart';
import '../utils/venue_status.dart';
import '../utils/venue_type_meta.dart';

/// كارد المكان اللي بيطلع تحت الخريطة لما تدوس على علامة.
class VenueMapPreviewCard extends StatelessWidget {
  final Venue venue;

  /// المسافة من المستخدم، أو null لو مش متاحة (بنخفي السطر).
  final String? distanceText;
  final VoidCallback onDetails;
  final VoidCallback onDirections;

  const VenueMapPreviewCard({
    super.key,
    required this.venue,
    required this.distanceText,
    required this.onDetails,
    required this.onDirections,
  });

  Color _toneColor(VenueStatusTone tone) {
    switch (tone) {
      case VenueStatusTone.good:
        return const Color(0xFF2E9E6B);
      case VenueStatusTone.bad:
        return const Color(0xFFD9534F);
      case VenueStatusTone.neutral:
        return const Color(0xFFE0A030);
      case VenueStatusTone.none:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = venueStatus(venue);
    final studyScore = venue.score?.studyScore;
    final hasScore = venue.hasScore && studyScore != null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(venue: venue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    const SizedBox(height: 4),
                    Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _toneColor(status.tone),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              status.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _toneColor(status.tone),
                              ),
                            ),
                          ),
                          if (venue.hasHours) ...[
                            const SizedBox(width: 8),
                            VenueOpenBadge(status: venue.openStatus),
                          ],
                        ],
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        if (distanceText != null)
                          _Meta(
                            icon: PhosphorIconsRegular.mapPin,
                            text: distanceText!,
                          ),
                        if (hasScore)
                          _Meta(
                            icon: PhosphorIconsRegular.star,
                            text:
                                '${studyScore.toStringAsFixed(1)} (${venue.score!.reviewsCount})',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onDetails,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'شوف التفاصيل',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: 'الاتجاهات',
                child: OutlinedButton(
                  onPressed: onDirections,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    side: const BorderSide(color: AppColors.borderSubtle),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Icon(Icons.directions_rounded, size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhosphorIcon(icon, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  final Venue venue;

  const _Thumb({required this.venue});

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: venueTypeGradient(venue.venueType),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: PhosphorIcon(
          venueTypeIcon(venue.venueType),
          size: 28,
          color: Colors.white,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 76,
        height: 76,
        child: venue.imageUrl == null
            ? fallback
            : Image.network(
                venue.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
