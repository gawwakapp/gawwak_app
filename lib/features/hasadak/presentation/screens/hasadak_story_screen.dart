import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/entities/hasadak_week.dart';
import '../hasadak_strings.dart';
import '../providers/hasadak_provider.dart';
import '../services/hasadak_share_service.dart';
import '../widgets/hasadak_story_card.dart';

/// معاينة كارت المشاركة + المشاركة.
///
/// الكارت نفسه بيتصوّر بـ RepaintBoundary، فالصورة بتطلع بنفس مقاس
/// الستوري (1080×1920) مش بنفس حجم المعاينة على الشاشة.
class HasadakStoryScreen extends ConsumerStatefulWidget {
  const HasadakStoryScreen({super.key});

  @override
  ConsumerState<HasadakStoryScreen> createState() => _HasadakStoryScreenState();
}

class _HasadakStoryScreenState extends ConsumerState<HasadakStoryScreen> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);

    try {
      final bytes = await captureHasadakCard(_cardKey);
      if (bytes == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text(HasadakStrings.shareFailed)),
        );
        return;
      }
      await ref
          .read(hasadakShareServiceProvider)
          .shareCardPng(bytes, text: HasadakStrings.shareMessage);
    } on HasadakShareUnavailable {
      messenger.showSnackBar(
        const SnackBar(content: Text(HasadakStrings.shareNeedsPackage)),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(HasadakStrings.shareFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weekState = ref.watch(hasadakWeekProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          title: const Text(HasadakStrings.shareScreenTitle),
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const PhosphorIcon(
              PhosphorIconsRegular.caretRight,
              size: 20,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: weekState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, stack) => const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                HasadakStrings.shareFailed,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppTypography.sizeBody,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          data: (week) => _StoryBody(
            week: week,
            cardKey: _cardKey,
            busy: _busy,
            onShare: _share,
          ),
        ),
      ),
    );
  }
}

class _StoryBody extends StatelessWidget {
  const _StoryBody({
    required this.week,
    required this.cardKey,
    required this.busy,
    required this.onShare,
  });

  final HasadakWeek week;
  final GlobalKey cardKey;
  final bool busy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    if (week.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            HasadakStrings.shareEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppTypography.sizeBody,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: FittedBox(
              fit: BoxFit.contain,
              child: RepaintBoundary(
                key: cardKey,
                child: HasadakStoryCard(week: week),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              const Text(
                HasadakStrings.sharePreviewNote,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppTypography.sizeMicro,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: HasadakStrings.shareButton,
                isLoading: busy,
                onPressed: busy ? null : onShare,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
