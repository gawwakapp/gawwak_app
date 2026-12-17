import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../crowd/presentation/providers/crowd_provider.dart';
import '../../../places/presentation/providers/user_location_provider.dart';
import '../../domain/entities/study_session.dart';
import '../hasadak_strings.dart';
import '../providers/hasadak_provider.dart';
import '../utils/hasadak_format.dart';

/// كارت القعدة في صفحة المكان.
///
/// نفس الكارت في كل الحالات، المحتوى بس هو اللي بيتغير:
/// قبل القعدة، القعدة شغالة، وبعد ما تتسجل. مفيش شاشة جديدة بتفتح.
class CheckinCard extends ConsumerStatefulWidget {
  const CheckinCard({super.key, required this.venueId});

  final String venueId;

  @override
  ConsumerState<CheckinCard> createState() => _CheckinCardState();
}

class _CheckinCardState extends ConsumerState<CheckinCard> {
  /// القعدة اللي لسه خلصانة — بنعرض ملخصها لحد ما المستخدم يمشي من الصفحة.
  StudySession? _finished;

  bool _busy = false;

  Future<void> _start() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);

    // موقع الموبايل وقت التسجيل، من نفس إذن الموقع اللي التطبيق بيستخدمه
    // في المسافات. لو الإذن مرفوض أو الموقع مش متاح، القعدة بتتسجل عادي
    // وبتحسب في حصادك، بس مش بتحسب في «زحمة دلوقتي».
    double? latitude;
    double? longitude;
    try {
      final position = await ref.read(userLocationProvider.future);
      latitude = position?.latitude;
      longitude = position?.longitude;
    } catch (_) {
      // مفيش موقع: بنكمل من غيره.
    }

    final outcome = await ref
        .read(hasadakCheckinProvider.notifier)
        .start(widget.venueId, latitude: latitude, longitude: longitude);

    if (!mounted) return;
    setState(() => _busy = false);

    if (outcome == CheckinOutcome.saved) {
      // الزحمة اتغيرت، فبنجيب الأرقام من جديد.
      ref.invalidate(crowdNowProvider);
    } else if (outcome == CheckinOutcome.failed) {
      messenger.showSnackBar(
        const SnackBar(content: Text(HasadakStrings.startFailed)),
      );
    }
  }

  Future<void> _finish(StudySession session) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);

    final outcome = await ref
        .read(hasadakCheckinProvider.notifier)
        .finish(session);

    if (!mounted) return;
    setState(() {
      _busy = false;
      if (outcome == CheckinOutcome.saved) {
        _finished = session.copyWith(endedAt: DateTime.now());
      }
    });

    if (outcome == CheckinOutcome.saved) {
      ref.invalidate(crowdNowProvider);
    }

    if (outcome == CheckinOutcome.tooShort) {
      messenger.showSnackBar(
        const SnackBar(content: Text(HasadakStrings.tooShort)),
      );
    } else if (outcome == CheckinOutcome.failed) {
      messenger.showSnackBar(
        const SnackBar(content: Text(HasadakStrings.finishFailed)),
      );
    }
  }

  Future<void> _cancel(StudySession session) async {
    if (_busy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text(
          HasadakStrings.cancelConfirmTitle,
          style: TextStyle(
            fontSize: AppTypography.sizeHeading,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          HasadakStrings.cancelConfirmBody,
          style: TextStyle(
            fontSize: AppTypography.sizeBodySmall,
            fontWeight: FontWeight.w600,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(HasadakStrings.cancelConfirmNo),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              HasadakStrings.cancelConfirmYes,
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final cancelled = await ref
        .read(hasadakCheckinProvider.notifier)
        .cancel(session);
    if (!mounted) return;
    setState(() => _busy = false);

    if (cancelled) {
      ref.invalidate(crowdNowProvider);
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text(HasadakStrings.cancelFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final runningState = ref.watch(runningSessionProvider);

    return runningState.when(
      loading: () => const _CardShell(
        child: SizedBox(
          height: 56,
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
      error: (error, stack) => _CardShell(
        child: _UnknownState(
          onRetry: () => ref.invalidate(runningSessionProvider),
        ),
      ),
      data: (running) {
        // فيه قعدة شغالة في مكان تاني: مبنسمحش بقعدتين مع بعض.
        if (running != null && running.venueId != widget.venueId) {
          return _CardShell(
            child: _ElsewhereState(session: running),
          );
        }
        if (running != null) {
          return _CardShell(
            child: _LiveState(
              session: running,
              busy: _busy,
              onFinish: () => _finish(running),
              onCancel: () => _cancel(running),
            ),
          );
        }

        final finished = _finished;
        if (finished != null) {
          return _CardShell(child: _DoneState(session: finished));
        }

        return _CardShell(
          child: _BeforeState(
            busy: _busy,
            onStart: _start,
          ),
        );
      },
    );
  }
}

/// الشكل الخارجي: نفس كارت الأماكن (نص قطر 20، بوردر، شادو).
class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: child,
    );
  }
}

/// مربع أيقونة 44×44 بنص قطر 14 — نفس منطق بادج «مفتوح».
class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.color, required this.background});

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(child: PhosphorIcon(icon, size: 22, color: color)),
    );
  }
}

class _BeforeState extends StatelessWidget {
  const _BeforeState({required this.busy, required this.onStart});

  final bool busy;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _IconBox(
              icon: PhosphorIconsRegular.timer,
              color: AppColors.primaryDark,
              background: AppColors.primary.withOpacity(0.10),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    HasadakStrings.checkinTitle,
                    style: TextStyle(
                      fontSize: AppTypography.sizeHeading,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    HasadakStrings.checkinSubtitle,
                    style: const TextStyle(
                      fontSize: AppTypography.sizeCaption,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CustomButton(
          text: HasadakStrings.checkinButton,
          isLoading: busy,
          onPressed: busy ? null : onStart,
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            HasadakStrings.checkinNote,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppTypography.sizeMicro,
              fontWeight: FontWeight.w600,
              color: AppColors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}

/// القعدة شغالة: تايمر بيعيد نفسه كل ثانية، ونقطة نابضة.
class _LiveState extends StatefulWidget {
  const _LiveState({
    required this.session,
    required this.busy,
    required this.onFinish,
    required this.onCancel,
  });

  final StudySession session;
  final bool busy;
  final VoidCallback onFinish;
  final VoidCallback onCancel;

  @override
  State<_LiveState> createState() => _LiveStateState();
}

class _LiveStateState extends State<_LiveState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.35,
      upperBound: 1,
    )..repeat(reverse: true);
    _elapsed = _currentElapsed();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed = _currentElapsed());
    });
  }

  Duration _currentElapsed() {
    final diff = DateTime.now().difference(widget.session.startedAt);
    return diff.isNegative ? Duration.zero : diff;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FadeTransition(
              opacity: _pulse,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                HasadakStrings.runningTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppTypography.sizeBodySmall,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                HasadakStrings.runningSince(
                  hasadakClock(widget.session.startedAt),
                ),
                style: const TextStyle(
                  fontSize: AppTypography.sizeMicro,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          hasadakTimer(_elapsed),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.1,
            color: AppColors.textPrimary,
            fontFeatures: [ui.FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          HasadakStrings.runningNote,
          style: TextStyle(
            fontSize: AppTypography.sizeMicro,
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: CustomButton(
                text: HasadakStrings.finishButton,
                isLoading: widget.busy,
                onPressed: widget.busy ? null : widget.onFinish,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: CustomButton(
                text: HasadakStrings.cancelButton,
                isOutlined: true,
                onPressed: widget.busy ? null : widget.onCancel,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DoneState extends StatelessWidget {
  const _DoneState({required this.session});

  final StudySession session;

  @override
  Widget build(BuildContext context) {
    final endedAt = session.endedAt;
    final summary = HasadakStrings.doneSummary(
      hasadakDuration(session.minutes()),
      hasadakClock(session.startedAt),
      endedAt == null ? '' : hasadakClock(endedAt),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _IconBox(
              icon: PhosphorIconsRegular.checkCircle,
              color: AppColors.success,
              background: AppColors.success.withOpacity(0.10),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    HasadakStrings.doneTitle,
                    style: TextStyle(
                      fontSize: AppTypography.sizeHeading,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    summary,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: AppTypography.sizeCaption,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                HasadakStrings.doneChip,
                style: TextStyle(
                  fontSize: AppTypography.sizeMicro,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => context.push(AppRoutes.hasadak),
              child: const Text(
                HasadakStrings.doneLink,
                style: TextStyle(
                  fontSize: AppTypography.sizeBodySmall,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// قعدة شغالة في مكان تاني.
class _ElsewhereState extends StatelessWidget {
  const _ElsewhereState({required this.session});

  final StudySession session;

  @override
  Widget build(BuildContext context) {
    final name = session.venueName.isEmpty
        ? HasadakStrings.fallbackVenueName
        : session.venueName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _IconBox(
              icon: PhosphorIconsRegular.timer,
              color: AppColors.primaryDark,
              background: AppColors.primary.withOpacity(0.10),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    HasadakStrings.runningElsewhereTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppTypography.sizeBodySmall,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$name · ${HasadakStrings.runningSince(hasadakClock(session.startedAt))}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppTypography.sizeCaption,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    HasadakStrings.runningElsewhereHint,
                    style: TextStyle(
                      fontSize: AppTypography.sizeCaption,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () =>
                context.push(AppRoutes.venueDetails(session.venueId)),
            child: const Text(
              HasadakStrings.runningElsewhereAction,
              style: TextStyle(
                fontSize: AppTypography.sizeBodySmall,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// مش عارفين نعرف فيه قعدة شغالة ولا لأ — منسيبش المستخدم يسجّل
/// قعدة تانية وهو مش متأكد.
class _UnknownState extends StatelessWidget {
  const _UnknownState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const PhosphorIcon(
          PhosphorIconsRegular.warningCircle,
          size: 22,
          color: AppColors.danger,
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            HasadakStrings.checkinUnknown,
            style: TextStyle(
              fontSize: AppTypography.sizeCaption,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: const Text(
            HasadakStrings.checkinRetry,
            style: TextStyle(
              fontSize: AppTypography.sizeCaption,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
