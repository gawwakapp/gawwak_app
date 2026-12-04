import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/supabase_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/data_sources/venues_remote_data_source.dart';
import '../../data/repositories/venues_repository_impl.dart';
import '../../domain/entities/venue.dart';
import '../../domain/repositories/venues_repository.dart';
import '../utils/venue_type_meta.dart';

// 1. Data Source
final venuesRemoteDataSourceProvider = Provider<VenuesRemoteDataSource>((ref) {
  return VenuesRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// 2. Repository
final venuesRepositoryProvider = Provider<VenuesRepository>((ref) {
  return VenuesRepositoryImpl(ref.watch(venuesRemoteDataSourceProvider));
});

/// حالة قايمة الأماكن: تحميل / بيانات / خطأ، مع الفلتر والبحث.
class VenuesNotifier extends StateNotifier<AsyncValue<List<Venue>>> {
  final VenuesRepository _repository;

  VenuesNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  String? _selectedType;
  String _search = '';

  /// كل طلب بياخد رقم، وبنعرض نتيجة آخر طلب بس.
  /// من غير ده، لو المستخدم كتب بسرعة الرد القديم ممكن يوصل بعد الجديد ويكتب فوقه.
  int _requestId = 0;

  String? get selectedType => _selectedType;
  String get searchTerm => _search;
  bool get hasFilters => _selectedType != null || _search.isNotEmpty;

  Future<void> load() async {
    final requestId = ++_requestId;

    // بنعرض التحميل أول مرة بس، عشان تغيير الفلتر ميعملش رعشة في الشاشة.
    if (state.value == null) {
      state = const AsyncValue.loading();
    }

    try {
      final venues = await _repository.getVenues(
        type: _selectedType,
        search: _search,
        // لو كتب اسم نوع زي "كافيه"، بنجيب كل الكافيهات.
        searchType: venueTypeFromSearch(_search),
      );

      // في طلب أحدث اتبعت بعد ده، فالنتيجة دي بقت قديمة.
      if (requestId != _requestId) return;

      state = AsyncValue.data(venues);
    } catch (e, st) {
      if (requestId != _requestId) return;
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setType(String? type) async {
    if (_selectedType == type) return;
    _selectedType = type;
    await load();
  }

  Future<void> search(String value) async {
    if (_search == value) return;
    _search = value;
    await load();
  }

  /// شيل الفلتر والبحث مع بعض بطلب واحد بدل طلبين.
  Future<void> clearFilters() async {
    _selectedType = null;
    _search = '';
    await load();
  }
}

// 3. الحالة الرئيسية
final venuesNotifierProvider =
    StateNotifierProvider<VenuesNotifier, AsyncValue<List<Venue>>>((ref) {
      // لما الحساب يتغير بنجيب الأماكن والتقييمات من جديد.
      ref.watch(authNotifierProvider.select((auth) => auth.value?.id));
      return VenuesNotifier(ref.watch(venuesRepositoryProvider));
    });

/// كل الأماكن من غير فلاتر ولا بحث، لشاشة "شوف الكل".
final allVenuesProvider = FutureProvider<List<Venue>>((ref) {
  ref.watch(authNotifierProvider.select((auth) => auth.value?.id));
  return ref.watch(venuesRepositoryProvider).getVenues();
});

/// مكان واحد بكل تفاصيله، لصفحة المكان.
final venueDetailsProvider = FutureProvider.family<Venue, String>((ref, id) {
  ref.watch(authNotifierProvider.select((auth) => auth.value?.id));
  return ref.watch(venuesRepositoryProvider).getVenueById(id);
});
