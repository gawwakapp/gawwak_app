import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../places/presentation/utils/venue_type_meta.dart';
import '../../domain/entities/hasadak_week.dart';
import '../hasadak_strings.dart';

/// كارت المكان المفضل: التدّرج والأيقونة من venue_type_meta
/// (نفس اللي كروت الأماكن بتستخدمه) عشان الشكل يفضل واحد.
class HasadakPlaceCard extends StatelessWidget {
  const HasadakPlaceCard({super.key, required this.place});

  final HarvestPlace place;

  @override
  Widget build(BuildContext context) {
    final name = place.name.isEmpty
        ? HasadakStrings.fallbackVenueName
        : place.name;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            HasadakStrings.favouriteLabel,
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
                width: 56,
                height: 56,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: venueTypeGradient(place.venueType),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: PhosphorIcon(
                    venueTypeIcon(place.venueType),
                    size: 24,
                    color: Colors.white.withOpacity(0.92),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppTypography.sizeField,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      HasadakStrings.favouriteMinutes(place.minutes),
                      style: const TextStyle(
                        fontSize: AppTypography.sizeCaption,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
