import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

void main() async {
  // 1. التأكد من تهيئة الـ Widgets قبل أي كود خارجي
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة Supabase (حط بياناتك هنا)
  await Supabase.initialize(
    url: 'https://mdhiikarsimsllgwgvjo.supabase.co',
    anonKey: 'sb_publishable_LMYpsKBSpj8hF0vDM8j1DQ_pUl20pWd',
  );

  // 3. لو التطبيق اتفتح من لينك "نسيت كلمة المرور"، اللينك نفسه بيبقى
  // أول راوت للتطبيق (gawwak://reset-password#...&type=recovery)،
  // فبنعلّم مسار الاستعادة من هنا بدري، قبل ما الـ session تتفتح
  // وقبل أول تحويل للحارس.
  final openedFromResetLink = WidgetsBinding
      .instance
      .platformDispatcher
      .defaultRouteName
      .contains('type=recovery');

  // 4. بنعمل الـ container بإيدينا ونقرا AuthNotifier قبل ما نبني أي واجهة،
  // عشان نبدأ نسمع أحداث تسجيل الدخول بدري. لو التطبيق اتفتح من لينك
  // "نسيت كلمة المرور" وهو مقفول، الحدث بييجي بدري جداً، ولو استنيناه
  // لبعد أول إطار في الشاشة ممكن نفوّته ويروح للهوم بدل شاشة الباسورد.
  final container = ProviderContainer();
  if (openedFromResetLink) {
    container.read(passwordRecoveryProvider.notifier).state = true;
  }
  container.read(authNotifierProvider);

  // 5. تشغيل التطبيق بنفس الـ container
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const GawwakApp(),
    ),
  );
}

