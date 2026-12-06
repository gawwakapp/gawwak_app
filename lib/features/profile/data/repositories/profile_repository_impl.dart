import '../../domain/repositories/profile_repository.dart';
import '../data_sources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<int> countMyReviews() => remoteDataSource.countMyReviews();

  @override
  Future<void> updateDisplayName(String displayName) async {
    final name = displayName.trim();

    // 1. الجدول الأول: ده المصدر اللي الناس بتشوفه.
    final saved = await remoteDataSource.updateUsersDisplayName(name);
    if (!saved) {
      // الاسم مش بيتحفظ من غير سكريبت الصلاحيات:
      // محتاج صلاحية update على العمود + سياسة تسمح للمستخدم يعدّل صفه.
      throw Exception('display_name_not_saved');
    }

    // 2. بعدين نسخة الـauth، عشان الترحيب في الشاشة الرئيسية
    //    يعرض نفس الاسم الجديد.
    await remoteDataSource.updateAuthDisplayName(name);
  }
}
