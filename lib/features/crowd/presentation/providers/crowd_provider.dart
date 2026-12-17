import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/supabase_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/data_sources/crowd_remote_data_source.dart';
import '../../data/repositories/crowd_repository_impl.dart';
import '../../domain/entities/crowd_now.dart';
import '../../domain/repositories/crowd_repository.dart';

// 1. Data Source
final crowdRemoteDataSourceProvider = Provider<CrowdRemoteDataSource>((ref) {
  return CrowdRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// 2. Repository
final crowdRepositoryProvider = Provider<CrowdRepository>((ref) {
  return CrowdRepositoryImpl(ref.watch(crowdRemoteDataSourceProvider));
});

/// كل قد إيه بنجيب الأرقام من جديد. الزحمة بتتغير بسرعة، والرقم القديم
/// أسوأ من مفيش رقم.
const Duration kCrowdRefreshInterval = Duration(minutes: 3);

/// زحمة كل الأماكن في طلب واحد، مفتاحة بـ venue id.
///
/// طلب واحد لكل التطبيق مش طلب لكل كارت: الدالة السيرفرية بترجّع
/// كل الأماكن النشطة، والكروت بتقرا منها.
final crowdNowProvider = FutureProvider<Map<String, CrowdNow>>((ref) async {
  ref.watch(authNotifierProvider.select((auth) => auth.value?.id));

  final timer = Timer(kCrowdRefreshInterval, () => ref.invalidateSelf());
  ref.onDispose(timer.cancel);

  return ref.watch(crowdRepositoryProvider).getCrowdNow();
});
