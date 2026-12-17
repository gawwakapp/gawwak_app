import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/entities/hasadak_week.dart';
import '../../domain/entities/study_session.dart';
import '../hasadak_strings.dart';
import '../providers/hasadak_provider.dart';
import '../utils/hasadak_format.dart';
import '../widgets/hasadak_place_card.dart';
import '../widgets/hasadak_title_card.dart';
import '../widgets/hasadak_week_card.dart';

/// شاشة حصادك: الأسبوع، اللقب، المكان المفضل، وآخر القعدات.
class HasadakScreen extends ConsumerWidget {
  const HasadakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekState = ref.watch(hasadakWeekProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          title: const Text(HasadakStrings.screenTitle),
          leading: const _CircleBackButton(),
        ),
        body: weekState.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, stack) => _ErrorView(
            onRetry: () => ref.invalidate(hasadakWeekProvider),
          ),
          data: (week) => _HasadakBody(week: week),
        ),
      ),
    );
  }
}

class _HasadakBody extends StatelessWidget {
  const _HasadakBody({required this.week});

  final HasadakWeek week;

  @override
  Widget build(BuildContext context) {
    final favourite = week.favouritePlace;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        HasadakWeekCard(week: week),
        const SizedBox(height: 12),
        HasadakTitleCard(week: week),
        if (favourite != null) ...[
          const SizedBox(height: 12),
          HasadakPlaceCard(place: favourite),
        ],
        const SizedBox(height: 20),
        CustomButton(
          text: HasadakStrings.shareButton,
          // من غير قعدات مفيش حاجة تتشارك، فالزرار بيتقفل بدل ما يفتح
          // شاشة فاضية.
          onPressed: week.isEmpty
              ? null
              : () => context.push(AppRoutes.hasadakStory),
        ),
        const SizedBox(height: 24),
        _LastSessions(sessions: week.sessions),
      ],
    );
  }
}

/// آخر القعدات: أول 5، وزرار «شوف الكل» لو فيه أكتر.
class _LastSessions extends StatefulWidget {
  const _LastSessions({required this.sessions});

  final List<StudySession> sessions;

  @override
  State<_LastSessions> createState() => _LastSessionsState();
}

class _LastSessionsState extends State<_LastSessions> {
  static const int _previewCount = 5;

  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final sessions = widget.sessions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          HasadakStrings.lastSessionsTitle,
          style: TextStyle(
            fontSize: AppTypography.sizeHeading,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        if (sessions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: const Text(
              HasadakStrings.lastSessionsEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTypography.sizeCaption,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          )
        else ...[
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _visibleCount(sessions); i++) ...[
                  _SessionRow(session: sessions[i]),
                  if (i != _visibleCount(sessions) - 1)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.borderSubtle,
                    ),
                ],
              ],
            ),
          ),
          if (sessions.length > _previewCount)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(() => _showAll = !_showAll),
                child: Text(
                  _showAll
                      ? HasadakStrings.showLess
                      : HasadakStrings.showAll,
                  style: const TextStyle(
                    fontSize: AppTypography.sizeBodySmall,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  int _visibleCount(List<StudySession> sessions) {
    return _showAll || sessions.length <= _previewCount
        ? sessions.length
        : _previewCount;
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final StudySession session;

  @override
  Widget build(BuildContext context) {
    final name = session.venueName.isEmpty
        ? HasadakStrings.fallbackVenueName
        : session.venueName;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppTypography.sizeBodySmall,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  hasadakSessionLine(session.startedAt, session.endedAt),
                  style: const TextStyle(
                    fontSize: AppTypography.sizeMicro,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            hasadakShortDuration(session.minutes()),
            style: const TextStyle(
              fontSize: AppTypography.sizeCaption,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// نفس زرار الرجوع اللي في صفحة المكان.
class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.borderSubtle),
        ),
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
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PhosphorIcon(
              PhosphorIconsRegular.warningCircle,
              size: 48,
              color: AppColors.danger,
            ),
            const SizedBox(height: 14),
            const Text(
              HasadakStrings.homeCardError,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTypography.sizeBody,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            CustomButton(
              text: HasadakStrings.checkinRetry,
              isOutlined: true,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
