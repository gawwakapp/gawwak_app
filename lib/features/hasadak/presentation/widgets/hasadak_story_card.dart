import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/hasadak_week.dart';
import '../hasadak_strings.dart';
import '../utils/hasadak_format.dart';
import '../utils/hasadak_titles.dart';

/// نسختين للكارت: الخضراء (الأساسية، هي هوية التطبيق) والغامقة (بديل
/// أقرب لستوري إنستجرام). الاتنين بنفس المحتوى.
enum HasadakStoryVariant { green, dark }

/// كارت المشاركة: 1080×1920 (مقاس ستوري إنستجرام).
///
/// ودجت منفصل عن الشاشة، بيتصوّر بـ RepaintBoundary عشان يتشارك كصورة.
/// مفيش أي رقم بيتحسب هنا — كله جاي من [week].
class HasadakStoryCard extends StatelessWidget {
  const HasadakStoryCard({
    super.key,
    required this.week,
    this.variant = HasadakStoryVariant.green,
  });

  final HasadakWeek week;
  final HasadakStoryVariant variant;

  /// مقاس الستوري. الـ preview بيعرضه مصغّر، والتصدير بياخده بالحجم ده.
  static const Size size = Size(1080, 1920);

  bool get _isDark => variant == HasadakStoryVariant.dark;

  @override
  Widget build(BuildContext context) {
    final title = pickHasadakTitle(week);
    final lastSession = week.sessions.isEmpty ? null : week.sessions.first;

    return SizedBox(
      width: size.width,
      height: size.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            // الأخضر: نفس جرادينت زرار التطبيق.
            // الغامق: نفس حبر النص textPrimary لحد الأخضر الغامق.
            colors: _isDark
                ? const [AppColors.textPrimary, AppColors.primaryDark]
                : const [AppColors.primaryLight, AppColors.primaryDark],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(72, 88, 72, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text(
                    HasadakStrings.storyBrand,
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    hasadakDateRange(week.weekStart, week.weekEnd),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.72),
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              Text(
                HasadakStrings.storyWeekLabel,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
              const SizedBox(height: 24),
              _BigNumber(week: week),
              const SizedBox(height: 18),
              Text(
                HasadakStrings.storyPlaces(week.placeCount),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.82),
                ),
              ),
              const Spacer(flex: 3),
              _StoryBars(week: week),
              const SizedBox(height: 44),
              Text(
                HasadakStrings.storyTitleLabel,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.72),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    // accentLime هو لون الهايلايت في التطبيق.
                    color: AppColors.accentLime,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    title.label,
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StoryCaption(HasadakStrings.storyFavouriteLabel),
                        const SizedBox(height: 8),
                        Text(
                          week.favouritePlace?.name.isNotEmpty == true
                              ? week.favouritePlace!.name
                              : HasadakStrings.fallbackVenueName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _StoryCaption(
                          HasadakStrings.storyFavouriteMinutes(
                            week.favouritePlace?.minutes ?? 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 32),
                  if (lastSession != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StoryCaption(HasadakStrings.storyLastLabel),
                          const SizedBox(height: 8),
                          Text(
                            hasadakShortDuration(lastSession.minutes()),
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _StoryCaption(
                            hasadakSessionLine(
                              lastSession.startedAt,
                              lastSession.endedAt,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// الرقم الكبير: الساعات والدقايق على سطرين.
class _BigNumber extends StatelessWidget {
  const _BigNumber({required this.week});

  final HasadakWeek week;

  static const TextStyle _numberStyle = TextStyle(
    fontSize: 170,
    fontWeight: FontWeight.w800,
    height: 1,
    color: Colors.white,
  );

  static const TextStyle _unitStyle = TextStyle(
    fontSize: 54,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    final hours = week.totalMinutes ~/ 60;
    final minutes = week.totalMinutes % 60;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('$hours', style: _numberStyle),
            const SizedBox(width: 18),
            Text(HasadakStrings.hourUnit, style: _unitStyle),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('$minutes', style: _numberStyle),
            const SizedBox(width: 18),
            Text(HasadakStrings.minuteUnit, style: _unitStyle),
          ],
        ),
      ],
    );
  }
}

class _StoryCaption extends StatelessWidget {
  const _StoryCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: Colors.white.withOpacity(0.72),
      ),
    );
  }
}

/// نفس أعمدة الأسبوع اللي في الشاشة، بس أكبر. الكارت مش بيحسب حاجة زيادة.
class _StoryBars extends StatelessWidget {
  const _StoryBars({required this.week});

  final HasadakWeek week;

  static const double _maxHeight = 190;
  static const double _emptyHeight = 14;

  @override
  Widget build(BuildContext context) {
    final maxMinutes = week.maxDayMinutes;

    return SizedBox(
      height: _maxHeight + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < 7; index++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: _heightFor(index, maxMinutes),
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: week.dayMinutes[index] > 0
                          ? Colors.white.withOpacity(
                              index == week.todayIndex ? 1 : 0.45,
                            )
                          : Colors.white.withOpacity(0.18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hasadakDayNames[index],
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: index == week.todayIndex
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: Colors.white.withOpacity(
                        index == week.todayIndex ? 1 : 0.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  double _heightFor(int index, int maxMinutes) {
    final minutes = week.dayMinutes[index];
    if (minutes <= 0 || maxMinutes <= 0) return _emptyHeight;
    final ratio = (minutes / maxMinutes).clamp(0.12, 1.0);
    return (_maxHeight * ratio).clamp(_emptyHeight, _maxHeight);
  }
}
