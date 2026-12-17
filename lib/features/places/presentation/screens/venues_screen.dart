import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/nav_layout.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../add_place/presentation/providers/add_place_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/venue.dart';
import '../providers/venues_provider.dart';
import '../utils/venue_type_meta.dart';
import '../widgets/venue_card.dart';
import '../../../hasadak/presentation/widgets/hasadak_home_card.dart';

/// الهوم سكرين: ترحيب، بحث، فلتر النوع، وأعلى ٣ أماكن تقييمًا.
class VenuesScreen extends ConsumerStatefulWidget {
  const VenuesScreen({super.key});

  @override
  ConsumerState<VenuesScreen> createState() => _VenuesScreenState();
}

class _VenuesScreenState extends ConsumerState<VenuesScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String? _selectedType;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// بنستنى المستخدم يخلص كتابة قبل ما نضرب request.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(venuesNotifierProvider.notifier).search(value.trim());
    });
  }

  Future<void> _refresh() async {
    await ref.read(venuesNotifierProvider.notifier).load();
  }

  void _selectType(String? type) {
    if (_selectedType == type) return;
    setState(() => _selectedType = type);
    ref.read(venuesNotifierProvider.notifier).setType(type);
  }

  void _clearFilters() {
    // مهم: بنلغي الـdebounce المستني، وإلا لو المستخدم كتب حاجة ودوس
    // "شيل الفلتر" قبل الـ400 مللي ثانية، الطلب القديم بيتبعت بعد المسح
    // وبيرجّع نتيجة البحث اللي المفروض اتشالت.
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _selectedType = null);
    ref.read(venuesNotifierProvider.notifier).clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).value;
    final venuesState = ref.watch(venuesNotifierProvider);
    // زرار الإضافة بيظهر للأدمن بس (والمنع الحقيقي في Supabase).
    final isAdmin = ref.watch(isAdminProvider).value ?? false;

    // في فلتر نوع أو بحث شغال؟
    final hasFilters =
        _selectedType != null || _searchController.text.trim().isNotEmpty;

    final displayName = (user?.displayName ?? '').trim();
    final firstName = displayName.isEmpty
        ? 'صديقي'
        : displayName.split(' ').first;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          // الشريط العايم بيغطي الحتة اللي تحت، فبنسيب مكانه بـ padding في القايمة.
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                // الشريط + مسافة الموبايل السفلية + هوا، عشان آخر كارد يطلع كله فوق الشريط.
                kFloatingNavHeight +
                    kFloatingNavBottomMargin +
                    kFloatingNavBreathing +
                    MediaQuery.of(context).viewPadding.bottom,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'أكتوبر منورة يا $firstName',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'ناوي تروح فين النهاردة؟',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isAdmin) ...[
                      _CircleIconButton(
                        icon: PhosphorIconsRegular.plus,
                        tooltip: 'إضافة مكان',
                        onTap: () async {
                          final added = await context.push<bool>(
                            AppRoutes.addPlace,
                          );
                          // بعد أي await لازم نتأكد إن الشاشة لسه موجودة،
                          // وإلا ref/setState بيتنفذوا على شاشة اتقفلت.
                          if (!mounted) return;
                          if (added == true) {
                            ref.invalidate(allVenuesProvider);
                            await ref
                                .read(venuesNotifierProvider.notifier)
                                .load();
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'دوّر على كافيه أو مكتبة...',
                    hintStyle: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textTertiary,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(right: 14, left: 8),
                      child: PhosphorIcon(
                        PhosphorIconsRegular.magnifyingGlass,
                        size: 19,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    border: _searchBorder(AppColors.borderSubtle),
                    enabledBorder: _searchBorder(AppColors.borderSubtle),
                    focusedBorder: _searchBorder(AppColors.primary),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _TypeChip(
                        label: 'الكل',
                        selected: _selectedType == null,
                        onTap: () => _selectType(null),
                      ),
                      // الأنواع من venue_type_meta بس، مفيش ليستة تانية هنا.
                      for (final meta in venueTypes)
                        _TypeChip(
                          label: meta.label,
                          selected: _selectedType == meta.value,
                          onTap: () => _selectType(meta.value),
                        ),
                    ],
                  ),
                ),
                if (!hasFilters) ...[
                  const SizedBox(height: 18),
                  const HasadakHomeCard(),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasFilters ? 'نتايج البحث' : 'أحسن الأماكن النهاردة',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (!hasFilters)
                      InkWell(
                        onTap: () => context.push(AppRoutes.allVenues),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Text(
                                'شوف الكل',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              SizedBox(width: 2),
                              PhosphorIcon(
                                PhosphorIconsRegular.caretLeft,
                                size: 12,
                                color: AppColors.primaryDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                venuesState.when(
                  loading: () => const _LoadingBox(),
                  error: (error, _) => _ErrorBox(onRetry: _refresh),
                  data: (venues) {
                    if (venues.isEmpty) {
                      return _EmptyBox(
                        hasFilter: hasFilters,
                        onClear: _clearFilters,
                      );
                    }

                    // من غير فلتر: أول ٣ بس. مع فلتر أو بحث: كل النتايج،
                    // عشان مفيش مكان يختفي من نتيجة بحث.
                    final shown = hasFilters ? venues : topRatedVenues(venues);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasFilters) ...[
                          Text(
                            '${venues.length} نتيجة',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        for (final venue in shown) ...[
                          VenueCard(
                            venue: venue,
                            onTap: () =>
                                context.push(AppRoutes.venueDetails(venue.id)),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _searchBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: 1),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.borderSubtle),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: PhosphorIcon(icon, size: 18, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            // الشيب المحدد بياخد جرادينت من الأخضر الأساسي للغامق، زي التصميم.
            gradient: selected
                ? const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: selected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primaryDark : AppColors.borderSubtle,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 160,
      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  final bool hasFilter;
  final VoidCallback onClear;

  const _EmptyBox({required this.hasFilter, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.storefront,
            size: 46,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            hasFilter ? 'مفيش نتايج للفلتر ده' : 'لسه مفيش أماكن هنا',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasFilter
                ? 'جرّب كلمة تانية أو شيل الفلتر'
                : 'أول ما نضيف أماكن هتظهر هنا',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          if (hasFilter) ...[
            const SizedBox(height: 16),
            CustomButton(
              text: 'شيل الفلتر',
              isOutlined: true,
              onPressed: onClear,
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _ErrorBox({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.warningCircle,
            size: 44,
            color: AppColors.danger,
          ),
          const SizedBox(height: 12),
          const Text(
            'مش عارفين نجيب الأماكن دلوقتي، جرّب تاني',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          CustomButton(text: 'جرّب تاني', isOutlined: true, onPressed: onRetry),
        ],
      ),
    );
  }
}
