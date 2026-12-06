import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/time_ago.dart';
import '../../domain/entities/review_comment.dart';
import '../providers/reviews_provider.dart';

/// قسم "آراء الناس" في صفحة المكان: آخر ٥ تعليقات، وزرار لباقي التعليقات.
class VenueCommentsSection extends ConsumerStatefulWidget {
  final String venueId;

  const VenueCommentsSection({super.key, required this.venueId});

  @override
  ConsumerState<VenueCommentsSection> createState() =>
      _VenueCommentsSectionState();
}

class _VenueCommentsSectionState extends ConsumerState<VenueCommentsSection> {
  static const int _previewCount = 5;

  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final commentsState = ref.watch(venueCommentsProvider(widget.venueId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'آراء الناس',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        commentsState.when(
          // بعد حفظ تقييم القسم بيتحدّث؛ بنسيب الآراء القديمة معروضة
          // لحد ما الجديدة توصل بدل ما القسم يفضى ويستنى.
          skipLoadingOnRefresh: true,
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
          error: (error, _) => _Note(
            text: 'مقدرناش نجيب الآراء دلوقتي',
            actionText: 'جرّب تاني',
            onAction: () => ref.invalidate(venueCommentsProvider(widget.venueId)),
          ),
          data: (comments) {
            if (comments.isEmpty) {
              return const _Note(
                text: 'لسه مفيش آراء، كن أول واحد يكتب رأيه في المكان ده',
              );
            }

            final visible = _showAll
                ? comments
                : comments.take(_previewCount).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final comment in visible) ...[
                  _CommentTile(comment: comment),
                  const SizedBox(height: 10),
                ],
                if (comments.length > _previewCount)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => setState(() => _showAll = !_showAll),
                      child: Text(
                        _showAll
                            ? 'اعرض أقل'
                            : 'شوف كل الآراء (${comments.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  final ReviewComment comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    final ago = timeAgoLabel(comment.postedAt);
    final initial = comment.authorName.characters.first.toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.surfaceVariant,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  comment.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (ago != null)
                Text(
                  ago,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comment.comment,
            style: const TextStyle(
              fontSize: 14,
              height: 1.7,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  final String? actionText;
  final VoidCallback? onAction;

  const _Note({required this.text, this.actionText, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          if (actionText != null) ...[
            const SizedBox(height: 6),
            TextButton(onPressed: onAction, child: Text(actionText!)),
          ],
        ],
      ),
    );
  }
}