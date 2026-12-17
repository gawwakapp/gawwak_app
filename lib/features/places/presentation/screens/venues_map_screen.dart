import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/nav_layout.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/entities/venue.dart';
import '../providers/user_location_provider.dart';
import '../providers/venues_provider.dart';
import '../utils/open_in_maps.dart';
import '../utils/venue_type_meta.dart';
import '../widgets/venue_map_preview_card.dart';

/// خريطة كل الأماكن (OpenStreetMap). الضغط على أي علامة بيفتح صفحة المكان.
class VenuesMapScreen extends ConsumerStatefulWidget {
  const VenuesMapScreen({super.key});

  @override
  ConsumerState<VenuesMapScreen> createState() => _VenuesMapScreenState();
}

class _VenuesMapScreenState extends ConsumerState<VenuesMapScreen> {
  /// مدينة ٦ أكتوبر.
  static const _center = LatLng(29.9285, 30.9188);
  static const _zoom = 12.0;

  final _controller = MapController();

  /// المكان المختار (الكارد اللي تحت بيعرضه).
  String? _selectedId;

  /// إحداثيات صالحة بس: مش ٠،٠ ومش برا المدى.
  static bool _hasCoordinates(Venue v) {
    final lat = v.latitude;
    final lng = v.longitude;
    if (!lat.isFinite || !lng.isFinite) return false;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return false;
    if (lat == 0 && lng == 0) return false;
    return true;
  }

  static Venue? _find(List<Venue> venues, String? id) {
    if (id == null) return null;
    for (final v in venues) {
      if (v.id == id) return v;
    }
    return null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(allVenuesProvider);
    // بيتطلب مرة واحدة؛ لو null بنخفي المسافة.
    final userLocation = ref.watch(userLocationProvider).value;
    // ارتفاع شريط التنقل العايم (المحتوى بيترسم تحته)، عشان الكارد والإسناد ميتغطوش.
    final bottomInset = MediaQuery.of(context).viewPadding.bottom +
        kFloatingNavBottomMargin +
        kFloatingNavHeight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: state.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => _MessageView(
            icon: PhosphorIconsRegular.warningCircle,
            title: 'مش عارفين نحمّل الخريطة دلوقتي، جرّب تاني',
            actionText: 'جرّب تاني',
            onAction: () => ref.invalidate(allVenuesProvider),
          ),
          data: (venues) {
            final located = venues.where(_hasCoordinates).toList();
            final missing = venues.length - located.length;
            final Venue? selected = _find(located, _selectedId);

            return Stack(
              children: [
                Positioned.fill(
                  child: FlutterMap(
                    mapController: _controller,
                    options: MapOptions(
                      initialCenter: _center,
                      initialZoom: _zoom,
                      minZoom: 11,
                      maxZoom: 17,
                      // الدوس على أي حتة فاضية في الخريطة بيقفل الكارد.
                      onTap: (_, _) {
                        if (_selectedId != null) {
                          setState(() => _selectedId = null);
                        }
                      },
                      // تفاعلات صريحة: سحب، بينش، دبل تاب. من غير تدوير ومن غير زوم بعجلة الماوس
                      // (التراك باد مش المفروض يزوّم وإنت بتسكرول).
                      interactionOptions: InteractionOptions(
                        flags: InteractiveFlag.drag |
                            InteractiveFlag.flingAnimation |
                            InteractiveFlag.pinchMove |
                            InteractiveFlag.pinchZoom |
                            InteractiveFlag.doubleTapZoom,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'gawwak_app',
                      ),
                      MarkerLayer(
                        markers: [
                          for (final venue in located)
                            Marker(
                              point: LatLng(venue.latitude, venue.longitude),
                              width: 52,
                              height: 52,
                              child: _VenueMarker(
                                venue: venue,
                                selected: venue.id == _selectedId,
                                onTap: () =>
                                    setState(() => _selectedId = venue.id),
                              ),
                            ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: bottomInset),
                        child: const RichAttributionWidget(
                          alignment: AttributionAlignment.bottomLeft,
                          attributions: [
                            TextSourceAttribution(
                              '© OpenStreetMap contributors',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  start: 16,
                  end: 16,
                  bottom: 16 + bottomInset,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) => SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(animation),
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: selected == null
                        ? const SizedBox.shrink(key: ValueKey('none'))
                        : VenueMapPreviewCard(
                            key: ValueKey(selected.id),
                            venue: selected,
                            distanceText: userLocation == null
                                ? null
                                : formatDistance(
                                    distanceMeters(
                                      userLocation,
                                      selected.latitude,
                                      selected.longitude,
                                    ),
                                  ),
                            onDetails: () => context.push(
                              AppRoutes.venueDetails(selected.id),
                            ),
                            onDirections: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final opened = await openVenueInMaps(
                                latitude: selected.latitude,
                                longitude: selected.longitude,
                                name: selected.name,
                              );
                              if (!opened) {
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'مقدرناش نفتح الخريطة، جرّب تاني',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                  ),
                ),
                // الطبقة دي بتغطي الكبسولات بس (فوق)، مش الخريطة كلها،
                // عشان السحب يوصل للخريطة من أي مكان تاني.
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _InfoPill(
                                text: venues.isEmpty
                                    ? 'لسه مفيش أماكن'
                                    : '${located.length} مكان على الخريطة',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: AppColors.surface,
                              shape: const CircleBorder(
                                side: BorderSide(color: AppColors.borderSubtle),
                              ),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _controller.move(_center, _zoom),
                                child: const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Icon(
                                    Icons.center_focus_strong_rounded,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (missing > 0) ...[
                          const SizedBox(height: 8),
                          _InfoPill(
                            text: '$missing مكان من غير موقع مش ظاهر على الخريطة',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _VenueMarker extends StatelessWidget {
  final Venue venue;
  final bool selected;
  final VoidCallback onTap;

  const _VenueMarker({
    required this.venue,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: venue.name,
        child: Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryDark : AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: selected ? 3.5 : 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: PhosphorIcon(
              venueTypeIcon(venue.venueType),
              size: selected ? 24 : 20,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String text;

  const _InfoPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String actionText;
  final VoidCallback onAction;

  const _MessageView({
    required this.icon,
    required this.title,
    required this.actionText,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon, size: 44, color: AppColors.danger),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(text: actionText, isOutlined: true, onPressed: onAction),
          ],
        ),
      ),
    );
  }
}
