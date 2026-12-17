import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/nav_layout.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

/// تاب «حسابي»: الاسم (قابل للتعديل)، الإيميل (مقفول)، عدد التقييمات، والخروج.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();

  /// الاسم المحفوظ في الحساب، عشان نعرف هل المستخدم غيّره ولا لأ.
  String _savedName = '';

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // الشاشة دي بتتفتح بس وانت مسجل دخول، فالاسم موجود هنا.
    _savedName =
        (ref.read(authNotifierProvider).value?.displayName ?? '').trim();
    _nameController.text = _savedName;
    // عشان زرار الحفظ يتفعّل ويتقفل مع كل حرف.
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  bool get _canSave {
    final name = _nameController.text.trim();
    return !_saving && name.isNotEmpty && name != _savedName;
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسمك الأول');
      return;
    }
    if (name == _savedName) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref.read(profileRepositoryProvider).updateDisplayName(name);
      // بنقرا المستخدم من جديد عشان الاسم اللي في الترحيب يتحدّث
      // من نفس المصدر اللي حفظنا فيه.
      await ref.read(authNotifierProvider.notifier).checkCurrentUser();
      if (!mounted) return;
      setState(() {
        _savedName = name;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ الاسم')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'مقدرناش نحفظ الاسم دلوقتي، جرّب تاني';
      });
    }
  }

  Future<void> _logout() async {
    await ref.read(authNotifierProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).value;
    final email = (user?.email ?? '').trim();
    final name = (user?.displayName ?? '').trim();
    final reviewsCount = ref.watch(myReviewCountProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(title: const Text(AppStrings.profileTab)),
        // السحب لتحت بيحدّث عدد التقييمات: التاب بيفضل محفوظ في الشريط،
        // فالرقم مش بيتجاب من جديد لوحده بعد ما تكتب تقييم.
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => ref.invalidate(myReviewCountProvider),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              // الشريط العايم بيغطي الحتة اللي تحت، فبنسيب مكانه.
              kFloatingNavHeight +
                  kFloatingNavBottomMargin +
                  kFloatingNavBreathing +
                  MediaQuery.of(context).viewPadding.bottom,
            ),
            children: [
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Avatar(initial: _initialOf(name)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? 'صديقي' : name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                email.isEmpty ? '—' : email,
                                textDirection: TextDirection.ltr,
                                textAlign: TextAlign.start,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      label: 'الاسم',
                      hintText: 'الاسم اللي هيظهر للناس',
                      controller: _nameController,
                      prefixIcon: const PhosphorIcon(
                        PhosphorIconsRegular.user,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('البريد الإلكتروني', style: AppTypography.fieldLabel),
                    const SizedBox(height: 8),
                    // الإيميل للقراءة بس: نفس شكل خانة الكتابة، بلون أهدى.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 17,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        email.isEmpty ? '—' : email,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.start,
                        style: AppTypography.fieldText.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'الإيميل مش بيتغيّر من هنا.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: AppTypography.fieldError),
                    ],
                    const SizedBox(height: 18),
                    CustomButton(
                      text: 'حفظ الاسم',
                      isLoading: _saving,
                      onPressed: _canSave ? _saveName : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Card(
                child: Row(
                  children: [
                    const PhosphorIcon(
                      PhosphorIconsRegular.star,
                      size: 22,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'التقييمات اللي كتبتها',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    reviewsCount.when(
                      loading: () => const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                      error: (error, stack) => const Text(
                        '—',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      data: (count) => Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: AppStrings.signOut,
                isOutlined: true,
                onPressed: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// أول حرف من الاسم، للدايرة اللي فوق.
  String _initialOf(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '؟';
    return trimmed.substring(0, 1);
  }
}

/// كارت أبيض بنفس شكل كروت التطبيق (نفس cardTheme في app_theme).
class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: child,
    );
  }
}

/// دايرة فيها أول حرف من الاسم.
class _Avatar extends StatelessWidget {
  final String initial;

  const _Avatar({required this.initial});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}
