import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gawwak_app/features/add_place/presentation/screens/add_place_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/all_venues_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/venue_details_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/venues_map_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/venues_screen.dart';
import 'package:gawwak_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main_shell.dart';

class AppRoutes {
  AppRoutes._();
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const home = '/home';
  static const map = '/map';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const allVenues = '/all-venues';
  static const addPlace = '/add-place';
  static const venueDetailsPath = '/venues/:id';

  /// رابط صفحة المكان الواحد.
  static String venueDetails(String id) => '/venues/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  // بيخلي الـ router يعيد الفحص كل ما حالة تسجيل الدخول تتغير
  final refresh = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  final sub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
    debugPrint('AUTH EVENT: ${data.event}');
    if (data.event == AuthChangeEvent.passwordRecovery) {
      ref.read(passwordRecoveryProvider.notifier).state = true;
      refresh.value++;
    }
  });
  ref.onDispose(sub.cancel);

  return GoRouter(
    initialLocation: AppRoutes.signIn,
    refreshListenable: refresh,
    redirect: (context, state) {
      if (ref.read(passwordRecoveryProvider)) {
        return state.matchedLocation == AppRoutes.resetPassword
            ? null
            : AppRoutes.resetPassword;
      }
      final auth = ref.read(authNotifierProvider);

      // أول فتحة للتطبيق ولسه بنفحص الـ session: متحركش
      if (auth.isLoading && !auth.hasValue) return null;

      final loggedIn = auth.value != null;
      final location = state.matchedLocation;
      final inAuthPages =
          location == AppRoutes.signIn ||
          location == AppRoutes.signUp ||
          location == AppRoutes.forgotPassword;

      if (!loggedIn && !inAuthPages) return AppRoutes.signIn;
      if (loggedIn && inAuthPages) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      // الشاشات الرئيسية جوه إطار فيه الشريط اللي تحت (الرئيسية / الخريطة).
      // أي صفحة برا الإطار ده (تفاصيل المكان، إضافة مكان، كل الأماكن)
      // بتتفتح فوقه على الشاشة كلها من غير الشريط.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const VenuesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.map,
                builder: (context, state) => const VenuesMapScreen(),
              ),
            ],
          ),
        ],
      ),
      // كل الأماكن، بتتفتح من "شوف الكل" في الهوم
      GoRoute(
        path: AppRoutes.allVenues,
        builder: (context, state) => const AllVenuesScreen(),
      ),
      // إضافة مكان: للأدمن بس (الصفحة نفسها بتفحص، وSupabase بيمنع الكتابة)
      GoRoute(
        path: AppRoutes.addPlace,
        builder: (context, state) => const AddPlaceScreen(),
      ),
      // صفحة المكان الواحد، بتتفتح لما تدوس على أي كارد
      GoRoute(
        path: AppRoutes.venueDetailsPath,
        builder: (context, state) => VenueDetailsScreen(
          venueId: state.pathParameters['id'] ?? '',
        ),
      ),
    ],
  );
});