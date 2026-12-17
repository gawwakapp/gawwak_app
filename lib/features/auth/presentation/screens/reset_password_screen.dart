import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/auth_error_handler.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import '../providers/auth_provider.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  /// true بعد ما كلمة المرور تتغير بنجاح، ساعتها بنعرض رسالة نجاح
  /// وزرار يدخله التطبيق، بدل ما يفضل واقف على نفس الشاشة.
  bool _saved = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.dangerBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.dangerLine),
        ),
        margin: const EdgeInsets.all(16),
        content: Row(
          children: [
            PhosphorIcon(
              PhosphorIconsFill.warningCircle,
              color: AppColors.danger,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(_passwordController.text);
      if (!mounted) return;
      // بنقفل مسار الاستعادة الأول، وبعدين بنحدّث حالة الدخول،
      // عشان الراوتر ميفضلش يرجّعه للشاشة دي.
      ref.read(passwordRecoveryProvider.notifier).state = false;
      await ref.read(authNotifierProvider.notifier).checkCurrentUser();
      if (!mounted) return;
      setState(() => _saved = true);
    } catch (e) {
      if (!mounted) return;
      _showError(AuthErrorHandler.getFriendlyErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/images/gawwak-logo-mark-color-1024.png',
                          width: 96,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          'كلمة مرور جديدة',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Center(
                        child: Text(
                          'اكتب كلمة المرور الجديدة وأكدها',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(alpha: 0.10),
                              blurRadius: 40,
                              offset: const Offset(0, 16),
                            ),
                          ],
                        ),
                        child: _saved ? _successContent() : _formContent(),
                      ),
                      const SizedBox(height: 12),
                      // زرار خروج: بيفك أي حد اتفتح على الشاشة دي ومش قادر
                      // يكمل (لينك قديم، أو session مش موجودة).
                      Center(
                        child: TextButton(
                          onPressed: () {
                            // الخروج بيقفل مسار الاستعادة كمان جوه الـ notifier،
                            // والراوتر بيوديه لشاشة الدخول لوحده.
                            ref.read(authNotifierProvider.notifier).logout();
                          },
                          child: const Text(
                            'تسجيل الخروج',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// فورم كلمة المرور الجديدة وتأكيدها.
  Widget _formContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: 'كلمة المرور الجديدة',
          hintText: '••••••••',
          controller: _passwordController,
          isPassword: true,
          prefixIcon: PhosphorIcon(
            PhosphorIconsRegular.lockKey,
          ),
          validator: AppValidators.validateSignUpPassword,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'تأكيد كلمة المرور',
          hintText: '••••••••',
          controller: _confirmController,
          isPassword: true,
          prefixIcon: PhosphorIcon(
            PhosphorIconsRegular.lockKey,
          ),
          validator: (value) {
            if (value != _passwordController.text) {
              return 'كلمتا المرور غير متطابقتين';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        CustomButton(
          text: 'حفظ',
          isLoading: _isLoading,
          onPressed: _onSave,
        ),
      ],
    );
  }

  /// رسالة النجاح بعد ما كلمة المرور تتغير.
  Widget _successContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsFill.checkCircle,
                color: AppColors.success,
                size: 34,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'تم تغيير كلمة المرور',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'تقدر تدخل التطبيق دلوقتي بكلمة المرور الجديدة.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 22),
        CustomButton(
          text: 'ادخل على جوّك',
          onPressed: () => context.go(AppRoutes.home),
        ),
      ],
    );
  }
}