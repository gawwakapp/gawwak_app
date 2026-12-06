import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/network/supabase_client.dart';
import '../../data/data_sources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/auth_change.dart';
import '../../domain/repositories/auth_repository.dart';

// 1. Data Source Provider
// (supabaseClientProvider بقى في core/network/supabase_client.dart
//  عشان الأماكن تستخدمه من غير ما تعتمد على فيتشر الـ auth)
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// 2. Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

// 3. Auth State Notifier (المسؤول عن حالة تسجيل الدخول)
class AuthNotifier extends StateNotifier<AsyncValue<AppUser?>> {
  final AuthRepository _repository;
  final Ref _ref;

  /// الاشتراك في أحداث تسجيل الدخول، بنلغيه لما الـ notifier يتقفل.
  StreamSubscription<AuthChange>? _authSubscription;

  AuthNotifier(this._repository, this._ref)
      : super(const AsyncValue.loading()) {
    // بنسمع تغييرات الـ auth من أول لحظة: توكن بيتجدد، توكن بيخلص،
    // المستخدم بيعمل خروج من شاشة تانية، أو التطبيق فتح من لينك استعادة.
    _authSubscription = _repository.watchAuthChanges().listen(_onAuthChange);
    checkCurrentUser();
  }

  void _onAuthChange(AuthChange change) {
    // لينك الاستعادة بييجي ومعه session، فلازم نعلّم الراوتر إن ده مسار
    // استعادة قبل ما نغيّر الحالة، عشان يوديه لشاشة الباسورد الجديد مش للهوم.
    if (change.isPasswordRecovery) {
      _ref.read(passwordRecoveryProvider.notifier).state = true;
    }
    state = AsyncValue.data(change.user);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  // فحص المستخدم الحالي أول ما التطبيق يفتح
  Future<void> checkCurrentUser() async {
    try {
      final user = await _repository.getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // إنشاء حساب.
  // بترجع true لو المستخدم دخل على طول،
  // وfalse لو الحساب اتعمل ومستني تأكيد الإيميل (أو لو حصل خطأ).
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      if (user == null) {
        // مفيش session: الحساب مستني تأكيد الإيميل، والشاشة هتوديه
        // لشاشة "شوف إيميلك".
        state = const AsyncValue.data(null);
        return false;
      }
      state = AsyncValue.data(user);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  // تسجيل دخول
  Future<void> login({required String email, required String password}) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.loginWithEmail(
        email: email,
        password: password,
      );
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // تسجيل خروج
  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      await _repository.logout();
      // لو كنا جوه مسار استعادة الباسورد، الخروج لازم يقفله كمان،
      // وإلا الراوتر يفضل يرجّع المستخدم لشاشة الباسورد الجديد.
      _ref.read(passwordRecoveryProvider.notifier).state = false;
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// 4. Auth State Provider الرئيسي
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AppUser?>>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider), ref);
});

// 5. Password Recovery State Provider
final passwordRecoveryProvider = StateProvider<bool>((ref) => false);