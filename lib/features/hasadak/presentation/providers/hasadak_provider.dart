import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/supabase_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/data_sources/hasadak_remote_data_source.dart';
import '../../data/repositories/hasadak_repository_impl.dart';
import '../../domain/entities/hasadak_week.dart';
import '../../domain/entities/study_session.dart';
import '../../domain/repositories/hasadak_repository.dart';

// 1. Data Source
final hasadakRemoteDataSourceProvider = Provider<HasadakRemoteDataSource>((
  ref,
) {
  return HasadakRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// 2. Repository
final hasadakRepositoryProvider = Provider<HasadakRepository>((ref) {
  return HasadakRepositoryImpl(ref.watch(hasadakRemoteDataSourceProvider));
});

/// عدد الأسابيع اللي بنجيبها من الداتابيز.
/// 12 أسبوع كفاية لحساب السلسلة وللمقارنة بالأسبوع اللي فات،
/// ومش بنجيب تاريخ الحساب كله كل مرة.
const int _weeksToLoad = 12;

/// حصاد الأسبوع الحالي: المجموع، الأيام، المكان المفضل، اللقب، والسلسلة.
/// الحساب كله بيحصل على الموبايل من القعدات، زي ما «مفتوح دلوقتي»
/// بيتحسب من ساعة الجهاز — مفيش view جديدة في الداتابيز.
final hasadakWeekProvider = FutureProvider<HasadakWeek>((ref) async {
  // لما الحساب يتغير بنجيب حصاد الحساب الجديد من الأول.
  ref.watch(authNotifierProvider.select((auth) => auth.value?.id));

  final now = DateTime.now();
  final since = hasadakShiftDays(
    hasadakWeekStart(now),
    -7 * (_weeksToLoad - 1),
  );
  final sessions = await ref
      .watch(hasadakRepositoryProvider)
      .getSessions(since: since);

  return buildHasadakWeek(sessions: sessions, now: now);
});

/// القعدة المفتوحة، لو فيه واحدة.
/// خفيفة عن قصد: صفحة المكان بتسأل عليها لوحدها من غير ما تجيب الأسبوع كله.
final runningSessionProvider = FutureProvider<StudySession?>((ref) {
  ref.watch(authNotifierProvider.select((auth) => auth.value?.id));
  return ref.watch(hasadakRepositoryProvider).getRunningSession();
});

/// نتيجة محاولة تسجيل قعدة.
enum CheckinOutcome {
  /// اتسجلت.
  saved,

  /// قصيرة جدًا (أقل من دقيقة) فمش بنسجلها.
  tooShort,

  /// حصل خطأ.
  failed,
}

/// تسجيل القعدة: بدء / إغلاق / إلغاء.
class HasadakCheckinNotifier extends StateNotifier<AsyncValue<void>> {
  HasadakCheckinNotifier(this._repository, this._ref)
    : super(const AsyncValue.data(null));

  final HasadakRepository _repository;
  final Ref _ref;

  Future<CheckinOutcome> start(
    String venueId, {
    double? latitude,
    double? longitude,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.startSession(
        venueId,
        latitude: latitude,
        longitude: longitude,
      );
      state = const AsyncValue.data(null);
      _refresh();
      return CheckinOutcome.saved;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return CheckinOutcome.failed;
    }
  }

  Future<CheckinOutcome> finish(StudySession session) async {
    final endedAt = DateTime.now();
    final minutes = endedAt.difference(session.startedAt).inMinutes;

    // قعدة أقل من دقيقة ملهاش معنى في الأرقام، فبنلغيها بدل ما تتسجل.
    if (minutes < kHasadakMinSessionMinutes) {
      final cancelled = await cancel(session);
      return cancelled ? CheckinOutcome.tooShort : CheckinOutcome.failed;
    }

    state = const AsyncValue.loading();
    try {
      await _repository.finishSession(session.id, endedAt);
      state = const AsyncValue.data(null);
      _refresh();
      return CheckinOutcome.saved;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return CheckinOutcome.failed;
    }
  }

  Future<bool> cancel(StudySession session) async {
    state = const AsyncValue.loading();
    try {
      await _repository.cancelSession(session.id, session.startedAt);
      state = const AsyncValue.data(null);
      _refresh();
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// بعد أي تغيير، الأسبوع والقعدة الشغالة بيتجابوا من جديد.
  void _refresh() {
    _ref.invalidate(hasadakWeekProvider);
    _ref.invalidate(runningSessionProvider);
  }
}

final hasadakCheckinProvider =
    StateNotifierProvider<HasadakCheckinNotifier, AsyncValue<void>>((ref) {
      return HasadakCheckinNotifier(ref.watch(hasadakRepositoryProvider), ref);
    });
