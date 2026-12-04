import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

void main() async {
  // 1. التأكد من تهيئة الـ Widgets قبل أي كود خارجي
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة Supabase (حط بياناتك هنا)
  await Supabase.initialize(
    url: 'https://mdhiikarsimsllgwgvjo.supabase.co',
    anonKey: 'sb_publishable_LMYpsKBSpj8hF0vDM8j1DQ_pUl20pWd',
  );

  // 3. تشغيل التطبيق مع Riverpod
  runApp(
    const ProviderScope(
      child: GawwakApp(),
    ),
  );
}