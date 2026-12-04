import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/custom_button.dart';
import '../providers/venues_provider.dart';
import '../widgets/venue_card.dart';

/// كل الأماكن اللي على التطبيق، من غير فلاتر ولا بحث.
class AllVenuesScreen extends ConsumerWidget {
  const AllVenuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venuesState = ref.watch(allVenuesProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(title: const Text('كل الأماكن')),
        body: venuesState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => _ErrorBox(
            onRetry: () => ref.invalidate(allVenuesProvider),
          ),
          data: (venues) {
            if (venues.isEmpty) return const _EmptyBox();

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async => ref.invalidate(allVenuesProvider),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                itemCount: venues.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) => VenueCard(
                  venue: venues[index],
                  onTap: () => context.push(
                    AppRoutes.venueDetails(venues[index].id),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.storefront,
              size: 54,
              color: AppColors.textTertiary,
            ),
            SizedBox(height: 14),
            Text(
              'لسه مفيش أماكن هنا',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorBox({required this.onRetry});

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
              'مش عارفين نجيب الأماكن دلوقتي، جرّب تاني',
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