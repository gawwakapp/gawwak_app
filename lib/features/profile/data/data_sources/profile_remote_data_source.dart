import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_tables.dart';

/// كل الكلام مع Supabase بتاع صفحة «حسابي» بيتكتب هنا وبس.
abstract class ProfileRemoteDataSource {
  Future<int> countMyReviews();

  /// بيرجّع true لو صف المستخدم في public.users اتعدّل فعلاً.
  Future<bool> updateUsersDisplayName(String displayName);

  /// تحديث النسخة اللي جوه الـ auth (user_metadata).
  Future<void> updateAuthDisplayName(String displayName);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final SupabaseClient supabaseClient;

  ProfileRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<int> countMyReviews() async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) return 0;

    // بنجيب الـ id بس وبنعدّهم هنا، عشان ميبقاش فيه اعتماد على طريقة
    // العد في PostgREST. عدد تقييمات مستخدم واحد رقم صغير، فمفيش مشكلة.
    final rows = await supabaseClient
        .from(SupabaseTables.reviews)
        .select('id')
        .eq('user_id', userId);
    return rows.length;
  }

  @override
  Future<bool> updateUsersDisplayName(String displayName) async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) return false;

    // select('id') بعد الـupdate بيرجّع الصفوف اللي اتعدلت فعلاً.
    // لو رجعت فاضية: يا إما مفيش صف للمستخدم، يا إما الـRLS منع التعديل
    // (الـRLS مبيرميش خطأ، بيرجّع صفر صفوف) — والاتنين معناهم إن السكريبت
    // بتاع الصلاحيات لسه ماتنفذش.
    final rows = await supabaseClient
        .from(SupabaseTables.users)
        .update({'display_name': displayName})
        .eq('id', userId)
        .select('id');

    return rows.isNotEmpty;
  }

  @override
  Future<void> updateAuthDisplayName(String displayName) async {
    // النسخة اللي جوه الـauth هي اللي التطبيق بيقرا منها الاسم في الترحيب
    // وفي الشاشة دي، فلازم تتغير مع الجدول عشان ميبقوش اسمين مختلفين.
    await supabaseClient.auth.updateUser(
      UserAttributes(data: {'display_name': displayName}),
    );
  }
}
