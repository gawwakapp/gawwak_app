import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/auth_error_handler.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/custom_button.dart';
import '../providers/auth_provider.dart';

/// شاشة "شوف إيميلك": بتتفتح بعد التسجيل لما Supabase يطلب تأكيد الإيميل.
/// الحساب موجود بس لسه مفيش session، فأي طلب محمي هيفشل لو دخل التطبيق
/// من غير ما يأكد.
class CheckEmailScreen extends ConsumerStatefulWidget {
  /// الإيميل اللي بعتنا عليه الرسالة (بييجي من الراوتر).
  final String email;

  const CheckEmailScreen({super.key, this.email = ''});

  @override
  ConsumerState<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends ConsumerState<CheckEmailScreen> {
  /// ثواني قبل ما يسمح بإعادة الإرسال، عشان مفيش إيميلات تتحرق
  /// (Supabase عندها حد أقصى للإيميلات في الساعة).
  static const int _cooldownSeconds = 60;

  int _secondsLeft = 0;
  Timer? _timer;
  bool _isResending = false;
  String? _message;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    if (_isResending || _secondsLeft > 0 || widget.email.isEmpty) return;
    setState(() {
      _isResending = true;
      _message = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .resendConfirmationEmail(widget.email);
      if (!mounted) return;
      setState(() {
        _message = 'بعتنالك رسالة تانية، بص في الوارد وفي الـ Spam.';
      });
      _startCooldown();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _message = AuthErrorHandler.getFriendlyErrorMessage(e);
      });
    } finally {
      if (mounted) setState(() => _isResending = false);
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
                        'شوف إيميلك',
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
                        'بعتنا رسالة فيها لينك تفعيل الحساب',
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: PhosphorIcon(
                                  PhosphorIconsRegular.envelopeSimple,
                                  color: AppColors.primaryDark,
                                  size: 30,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (widget.email.isNotEmpty) ...[
                            const Center(
                              child: Text(
                                'الرسالة اتبعتت على',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Center(
                              // الإيميل إنجليزي، فبنعرضه من الشمال لليمين
                              // عشان يبان صح جوه شاشة عربي.
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  widget.email,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],
                          const Text(
                            'افتح الرسالة ودوس على اللينك عشان تفعّل حسابك، '
                            'وبعدها ارجع سجّل دخول من هنا.',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (widget.email.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            CustomButton(
                              text: _secondsLeft > 0
                                  ? 'ابعت تاني بعد $_secondsLeft ثانية'
                                  : 'ابعت الرسالة تاني',
                              isOutlined: true,
                              isLoading: _isResending,
                              onPressed: _secondsLeft > 0 ? null : _resend,
                            ),
                          ],
                          if (_message != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _message!,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'فعّلت حسابك؟',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.signIn),
                          child: const Text(
                            'سجّل دخول',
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
    );
  }
}