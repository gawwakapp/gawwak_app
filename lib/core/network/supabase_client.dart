import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// عميل Supabase الواحد اللي كل الفيتشرز بتقرأ منه.
/// مكانه هنا في core عشان أي فيتشر يستخدمه من غير ما يعتمد على فيتشر تاني.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});