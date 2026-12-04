import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/supabase_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/data_sources/add_place_remote_data_source.dart';
import '../../data/repositories/add_place_repository_impl.dart';
import '../../domain/entities/new_venue.dart';
import '../../domain/repositories/add_place_repository.dart';

// 1. Data Source
final addPlaceRemoteDataSourceProvider = Provider<AddPlaceRemoteDataSource>((
  ref,
) {
  return AddPlaceRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// 2. Repository
final addPlaceRepositoryProvider = Provider<AddPlaceRepository>((ref) {
  return AddPlaceRepositoryImpl(ref.watch(addPlaceRemoteDataSourceProvider));
});

/// هل المستخدم الحالي أدمن؟ بيتحدّث لوحده لما تسجيل الدخول يتغير.
/// ده بيتحكم في العرض بس (زرار الإضافة)، والمنع الحقيقي بسياسات Supabase.
/// أي خطأ بيتحسب "مش أدمن".
final isAdminProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(authNotifierProvider).value;
  if (user == null) return false;
  try {
    return await ref.watch(addPlaceRepositoryProvider).isCurrentUserAdmin();
  } catch (_) {
    return false;
  }
});

/// إضافة مكان: تحميل، وبعدين نتيجة.
class AddPlaceNotifier extends StateNotifier<AsyncValue<void>> {
  final AddPlaceRepository _repository;

  AddPlaceNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<AddPlaceResult> submit(NewVenueDraft draft) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addVenue(draft);
      state = const AsyncValue.data(null);
      return AddPlaceResult.saved;
    } on VenuePhotoLinkException {
      state = const AsyncValue.data(null);
      return AddPlaceResult.savedWithoutPhoto;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return AddPlaceResult.failed;
    }
  }
}

final addPlaceSubmitProvider =
    StateNotifierProvider<AddPlaceNotifier, AsyncValue<void>>((ref) {
  return AddPlaceNotifier(ref.watch(addPlaceRepositoryProvider));
});
