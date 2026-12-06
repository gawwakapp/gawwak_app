import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/supabase_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/data_sources/profile_remote_data_source.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';

// 1. Data Source
final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((
  ref,
) {
  return ProfileRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// 2. Repository
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider));
});

// 3. عدد التقييمات اللي المستخدم الحالي كتبها.
// بنراقب مين المستخدم: لما الحساب يتغير الرقم بيتجاب من جديد.
final myReviewCountProvider = FutureProvider<int>((ref) {
  ref.watch(authNotifierProvider.select((auth) => auth.value?.id));
  return ref.watch(profileRepositoryProvider).countMyReviews();
});
