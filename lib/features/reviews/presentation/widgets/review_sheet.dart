import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/venue_review.dart';
import '../providers/reviews_provider.dart';

/// بتفتح شيت التقييم من صفحة المكان.
/// [onSaved] بتتنادى بعد ما التقييم يتحفظ، والشاشة اللي فتحت الشيت
/// هي اللي بتحدّث نفسها (الفيتشر ده مبيعرفش حاجة عن الأماكن).
Future<void> showReviewSheet(
  BuildContext context, {
  required String venueId,
  required String venueName,
  VoidCallback? onSaved,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => ReviewSheet(
      venueId: venueId,
      venueName: venueName,
      onSaved: onSaved,
    ),
  );
}

class ReviewSheet extends ConsumerStatefulWidget {
  final String venueId;
  final String venueName;
  final VoidCallback? onSaved;

  const ReviewSheet({
    super.key,
    required this.venueId,
    required this.venueName,
    this.onSaved,
  });

  @override
  ConsumerState<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<ReviewSheet> {
  final _commentController = TextEditingController();

  // التلات قيم بتبدأ null = المستخدم لسه ما اختارش.
  // مش ٣، عشان ما ينفعش تقييم يتحفظ من غير ما هو يختار بنفسه.
  int? _quietness;
  int? _wifi;
  int? _outlets;

  bool _isSubmitting = false;
  String? _error;

  /// بنحمّل تقييمه القديم أول ما الشيت يفتح، وزرار الحفظ مقفول لحد ما يخلص.
  bool _loadingExisting = true;

  /// هل كان عنده تعليق محفوظ؟ لو أيوه وفضّى الخانة، ده معناه إنه عايز يمسحه.
  bool _hadComment = false;

  /// هل قدرنا نقرا تقييمه القديم فعلاً؟ لو لأ مبنمسحش أي تعليق قديم.
  bool _loadedExisting = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    try {
      final existing = await ref
          .read(reviewsRepositoryProvider)
          .getMyReview(widget.venueId);
      if (!mounted) return;
      setState(() {
        _loadedExisting = true;
        if (existing != null) {
          _quietness = existing.quietness;
          _wifi = existing.wifi;
          _outlets = existing.outlets;
          final text = (existing.comment ?? '').trim();
          _hadComment = text.isNotEmpty;
          _commentController.text = text;
        }
        _loadingExisting = false;
      });
    } catch (_) {
      // لو القراءة فشلت بنكمّل بالقيم الافتراضية، ومش هنلمس تعليقه القديم.
      if (!mounted) return;
      setState(() => _loadingExisting = false);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  /// null = متلمسش التعليق القديم، '' = اتمسح عن قصد، غير كده النص الجديد.
  String? _commentFor(String raw) {
    final text = raw.trim();
    if (text.isNotEmpty) return text;
    // الخانة فاضية: لو كان فيه تعليق محمّل وهو فضّاه يبقى مسح، غير كده منلمسش حاجة.
    return (_loadedExisting && _hadComment) ? '' : null;
  }

  Future<void> _submit() async {
    // لحد ما نقرا تقييمه القديم مفيش حفظ، عشان مفيش حاجة تتكتب فوقه بالغلط.
    if (_loadingExisting) return;

    // لازم يختار التلات حاجات بنفسه: مفيش حفظ بأرقام افتراضية.
    final quietness = _quietness;
    final wifi = _wifi;
    final outlets = _outlets;
    if (quietness == null || wifi == null || outlets == null) {
      setState(() => _error = 'اختار تقييمك في الهدوء والواي فاي والفيش الأول');
      return;
    }

    final user = ref.read(authNotifierProvider).value;
    if (user == null) {
      setState(() => _error = 'لازم تكون مسجل دخول عشان تقيّم');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final draft = VenueReviewDraft(
      venueId: widget.venueId,
      userId: user.id,
      quietness: quietness,
      wifi: wifi,
      outlets: outlets,
      comment: _commentFor(_commentController.text),
    );

    final saved = await ref.read(reviewSubmitProvider.notifier).submit(draft);

    if (!mounted) return;

    if (!saved) {
      setState(() {
        _isSubmitting = false;
        _error = 'مقدرناش نحفظ التقييم، جرّب تاني';
      });
      return;
    }

    // بنحدّث الصفحة والقوايم عشان الأرقام الجديدة تظهر فورًا.
    widget.onSaved?.call();

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('تم تسجيل تقييمك، شكرًا!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'قيّم المكان',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.venueName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                if (_loadingExisting)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: AppColors.primary,
                    ),
                  ),
                _RatingRow(
                  icon: PhosphorIconsRegular.speakerSimpleHigh,
                  label: 'هدوء',
                  value: _quietness,
                  onChanged: (value) => setState(() => _quietness = value),
                ),
                _RatingRow(
                  icon: PhosphorIconsRegular.wifiHigh,
                  label: 'واي فاي',
                  value: _wifi,
                  onChanged: (value) => setState(() => _wifi = value),
                ),
                _RatingRow(
                  icon: PhosphorIconsRegular.plug,
                  label: 'فيش',
                  value: _outlets,
                  onChanged: (value) => setState(() => _outlets = value),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'حابب تقول حاجة عن المكان؟ (اختياري)',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textTertiary,
                    ),
                    filled: true,
                    fillColor: AppColors.canvas,
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.borderSubtle,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.borderSubtle,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                CustomButton(
                  text: 'احفظ التقييم',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// رمادي فاتح للنجوم اللي لسه متختارتش.
const Color _starIdle = Color(0xFFCBD2D9);

class _RatingRow extends StatelessWidget {
  final IconData icon;
  final String label;

  /// null = لسه ما اختارش، فكل النجوم بتظهر فاضية.
  final int? value;
  final ValueChanged<int> onChanged;

  const _RatingRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          PhosphorIcon(icon, size: 17, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          SizedBox(
            width: 62,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Spacer(),
          for (var i = 1; i <= 5; i++)
            GestureDetector(
              onTap: () => onChanged(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                // النجمة بتتملي كلها بالأخضر لما تتختار، والباقي حدود رمادي فاتح.
                child: Icon(
                  i <= (value ?? 0)
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 28,
                  color: i <= (value ?? 0) ? AppColors.primary : _starIdle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

