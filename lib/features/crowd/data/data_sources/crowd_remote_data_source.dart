import 'package:supabase_flutter/supabase_flutter.dart';

/// كل الكلام مع Supabase بتاع الزحمة بيتكتب هنا وبس.
abstract class CrowdRemoteDataSource {
  /// بتنادي الدالة المجمّعة على السيرفر.
  /// ملاحظة مهمة: مفيش أي select على study_sessions هنا — RLS بيمنع
  /// المستخدم يشوف صفوف غيره، وده مقصود. الرقم بييجي من الدالة بس.
  Future<List<Map<String, dynamic>>> fetchCrowdNow();
}

class CrowdRemoteDataSourceImpl implements CrowdRemoteDataSource {
  CrowdRemoteDataSourceImpl(this.supabaseClient);

  final SupabaseClient supabaseClient;

  /// اسم الدالة في الداتابيز (sql/crowd_now.sql).
  static const String _crowdFunction = 'gawwak_crowd_now';

  @override
  Future<List<Map<String, dynamic>>> fetchCrowdNow() async {
    final rows = await supabaseClient.rpc(_crowdFunction);
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }
}
