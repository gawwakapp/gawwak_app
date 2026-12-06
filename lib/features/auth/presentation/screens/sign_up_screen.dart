import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gawwak_app/features/auth/presentation/screens/sign_in_screen.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../providers/auth_provider.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/errors/auth_error_handler.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import '../../../../core/router/app_router.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final loggedIn = await ref.read(authNotifierProvider.notifier).signUp(
          email: email,
          password: _passwordController.text,
          displayName: _nameController.text.trim(),
        );

    if (!mounted) return;

    // لو الحساب اتعمل بس مستني تأكيد الإيميل، بنوديه لشاشة "شوف إيميلك".
    // لو دخل على طول (تأكيد الإيميل مقفول في Supabase) الراوتر بيوديه للهوم لوحده.
    // ولو فيه خطأ مفيش hasValue، فمش بننقل، والسنيك بار بيشرح اللي حصل.
    if (!loggedIn && ref.read(authNotifierProvider).hasValue) {
      context.go(AppRoutes.checkEmailWith(email));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    // متابعة الأخطاء وعرض رسالة واضحة وشيك
    ref.listen(authNotifierProvider, (previous, next) {
      next.whenOrNull(
        error: (error, _) {
          final friendlyMessage = AuthErrorHandler.getFriendlyErrorMessage(
            error,
          );

          ScaffoldMessenger.of(context).clearSnackBars(); // مسح أي تنبيه قديم
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior:
                  SnackBarBehavior.floating, // يخليه عائم ومش لازق في الحواف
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
                      friendlyMessage,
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
        },
      );
    });

    final isLoading = authState.isLoading;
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
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          'انضم لمجتمع جَوَّك ',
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
                          'اكتشف أماكن المذاكرة والعمل وشارك تقييمك الحقيقي',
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
                              color: AppColors.primaryDark.withOpacity(0.10),
                              blurRadius: 40,
                              offset: const Offset(0, 16),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              label: 'الاسم بالكامل',
                              hintText: 'مثال: أحمد محمد',
                              controller: _nameController,
                              prefixIcon: PhosphorIcon(
                                PhosphorIconsRegular.user,
                              ),
                              validator: AppValidators.validateName,
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              label: 'البريد الإلكتروني',
                              hintText: 'name@example.com',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: PhosphorIcon(
                                PhosphorIconsRegular.envelopeSimple,
                              ),
                              validator: AppValidators.validateEmail,
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              label: 'كلمة المرور',
                              hintText: '••••••••',
                              controller: _passwordController,
                              isPassword: true,
                              prefixIcon: PhosphorIcon(
                                PhosphorIconsRegular.lockKey,
                              ),
                              validator: AppValidators.validateSignUpPassword,
                            ),
                            const SizedBox(height: 24),
                            CustomButton(
                              text: 'إنشاء الحساب',
                              isLoading: isLoading,
                              onPressed: _onSignUp,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'عندك حساب؟',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go(AppRoutes.signIn),
                            child: const Text(
                              'سجل دخول ',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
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
}