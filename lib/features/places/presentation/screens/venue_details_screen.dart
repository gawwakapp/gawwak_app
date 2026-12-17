import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../crowd/presentation/widgets/crowd_now_card.dart';
import '../../../hasadak/presentation/widgets/checkin_card.dart';
import '../../../reviews/presentation/providers/reviews_provider.dart';
import '../../../reviews/presentation/widgets/venue_comments_section.dart';
import '../../../reviews/presentation/widgets/review_sheet.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_hours.dart';
import '../providers/venues_provider.dart';
import '../utils/open_in_maps.dart';
import '../utils/venue_type_meta.dart';
import '../widgets/venue_card.dart';

/// صفحة المكان: الصورة، الاسم، العنوان، الوصف، وكل أرقام التقييم.
class VenueDetailsScreen extends ConsumerWidget {
  final String venueId;

  const VenueDetailsScreen({super.key, required this.venueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venueState = ref.watch(venueDetailsProvider(venueId));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: venueState.when(
          // بعد حفظ تقييم بنعمل تحديث للصفحة. السطر ده بيخلي الأرقام
          // القديمة تفضل معروضة لحد ما الجديدة توصل، بدل ما الصفحة تفضى
          // وتستنى التحميل من الأول.
          skipLoadingOnRefresh: true,
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => _ErrorView(
            onRetry: () => ref.invalidate(venueDetailsProvider(venueId)),
          ),
          data: (venue) => _DetailsBody(venue: venue),
        ),
      ),
    );
  }
}

class _DetailsBody extends ConsumerWidget {
  final Venue venue;

  const _DetailsBody({required this.venue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final score = venue.score;
    final hasScores = score != null && score.reviewsCount > 0;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Hero(venue: venue),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                venue.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: PhosphorIcon(
                      PhosphorIconsRegular.mapPin,
                      size: 17,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      venue.address,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              // المواعيد من جدول venue_hours، وهو نفسه اللي البادج
              // ("مفتوح / مقفول") بيتحسب منه، فالكلام والبادج ما يتناقضوش.
              if (venue.hasHours) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: PhosphorIcon(
                        PhosphorIconsRegular.clock,
                        size: 17,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final line in weeklyHoursLines(venue.hours))
                            Text(
                              line,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                height: 1.7,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ] else if ((venue.workingHours ?? '').trim().isNotEmpty) ...[
                // مكان لسه مالوش مواعيد مسجلة في venue_hours: بنعرض النص
                // القديم. ومفيش بادج بيظهر في الحالة دي، فمفيش حاجة تتناقض معاه.
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: PhosphorIcon(
                        PhosphorIconsRegular.clock,
                        size: 17,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        venue.workingHours!.trim(),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              // «زحمة دلوقتي»: الرقم والحالة من القعدات المسجلة.
              const SizedBox(height: 18),
              CrowdNowCard(venueId: venue.id),
              if ((venue.description ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                const _SectionTitle('عن المكان'),
                const SizedBox(height: 8),
                Text(
                  venue.description!.trim(),
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.8,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              // كارت القعدة: قبل / شغالة / بعد. الزرارين اللي تحت
              // زي ما هما بالظبط.
              CheckinCard(venueId: venue.id),
              const SizedBox(height: 12),
              CustomButton(
                text: 'افتح على الخريطة',
                isOutlined: true,
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final opened = await openVenueInMaps(
                    latitude: venue.latitude,
                    longitude: venue.longitude,
                    name: venue.name,
                  );
                  if (!opened) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('مقدرناش نفتح الخريطة على الموبايل ده'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'قيّم المكان',
                onPressed: () => showReviewSheet(
                  context,
                  venueId: venue.id,
                  venueName: venue.name,
                  // بعد الحفظ بنحدّث الصفحة والقوايم عشان الأرقام الجديدة تظهر فورًا.
                  onSaved: () {
                    ref.invalidate(venueDetailsProvider(venue.id));
                    ref.invalidate(allVenuesProvider);
                    ref.invalidate(venueCommentsProvider(venue.id));
                    // القايمة بنعملها تحديث بدل invalidate: الـinvalidate بيعمل
                    // notifier جديد، والجديد بيرجع من غير بحث ولا فلتر،
                    // فالشيب اللي المستخدم مختاره يفضل مختار والنتايج ترجع كلها.
                    ref.read(venuesNotifierProvider.notifier).load();
                  },
                ),
              ),
              const SizedBox(height: 22),
              const _SectionTitle('تقييم الناس'),
              const SizedBox(height: 10),
              if (hasScores)
                _ScoresCard(score: score)
              else if (venue.scoresUnavailable)
                _ScoresErrorCard(
                  onRetry: () => ref.invalidate(venueDetailsProvider(venue.id)),
                )
              else
                const _NoScoresCard(),
              const SizedBox(height: 22),
              VenueCommentsSection(venueId: venue.id),
            ],
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  final Venue venue;

  const _Hero({required this.venue});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: venueTypeGradient(venue.venueType),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            if (venue.imageUrl != null)
              Positioned.fill(
                child: Image.network(
                  venue.imageUrl!,
                  fit: BoxFit.cover,
                  // لو الصورة فشلت تتحمّل، التدرّج اللي ورا هو اللي بيبان.
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              )
            else
              Center(
                child: PhosphorIcon(
                  venueTypeIcon(venue.venueType),
                  size: 64,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
            Positioned(
              top: 8,
              right: 12,
              child: Material(
                color: AppColors.surface,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(9),
                    child: PhosphorIcon(
                      PhosphorIconsRegular.caretRight,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 14,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(12),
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
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _ScoresCard extends StatelessWidget {
  final VenueScore score;

  const _ScoresCard({required this.score});

  @override
  Widget build(BuildContext context) {
    final updated = lastUpdatedLabel(score.lastReviewAt);

    final rows = <Widget>[
      if (score.quietness != null)
        _ScoreRow(
          icon: PhosphorIconsRegular.speakerSimpleHigh,
          label: 'هدوء',
          value: score.quietness!,
        ),
      if (score.wifi != null)
        _ScoreRow(
          icon: PhosphorIconsRegular.wifiHigh,
          label: 'واي فاي',
          value: score.wifi!,
        ),
      if (score.outlets != null)
        _ScoreRow(
          icon: PhosphorIconsRegular.plug,
          label: 'فيش',
          value: score.outlets!,
        ),
    ];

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
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1) const SizedBox(height: 14),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              if (updated != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    updated,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                'من ${score.reviewsCount} تقييم',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;

  const _ScoreRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  Color get _barColor {
    if (value >= 4) return AppColors.primary;
    if (value >= 3) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PhosphorIcon(icon, size: 17, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        SizedBox(
          width: 62,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (value / 5).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(_barColor),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          value.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _NoScoresCard extends StatelessWidget {
  const _NoScoresCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.star,
            size: 40,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 10),
          const Text(
            'لسه مفيش تقييمات للمكان ده',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'أول ما حد يقيّمه هتظهر أرقام الهدوء والواي فاي والفيش هنا',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// لما طلب التقييمات نفسه يفشل: شكل مختلف عن "لسه مفيش تقييمات"،
/// وزرار يجرّب تاني، عشان المستخدم يعرف إن المشكلة في الاتصال مش في المكان.
class _ScoresErrorCard extends StatelessWidget {
  final VoidCallback onRetry;

  const _ScoresErrorCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.dangerLine),
      ),
      child: Column(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.warningCircle,
            size: 40,
            color: AppColors.danger,
          ),
          const SizedBox(height: 10),
          const Text(
            'مقدرناش نجيب تقييمات المكان دلوقتي',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'دي مشكلة في الاتصال، مش معناها إن المكان ملوش تقييمات',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          CustomButton(
            text: 'جرّب تاني',
            isOutlined: true,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.warningCircle,
              size: 48,
              color: AppColors.danger,
            ),
            const SizedBox(height: 14),
            const Text(
              'مش عارفين نجيب المكان ده دلوقتي',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            CustomButton(
              text: 'جرّب تاني',
              isOutlined: true,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

