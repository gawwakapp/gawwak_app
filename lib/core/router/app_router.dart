import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gawwak_app/features/add_place/presentation/screens/add_place_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/all_venues_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/venue_details_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/venues_map_screen.dart';
import 'package:gawwak_app/features/places/presentation/screens/venues_screen.dart';
import 'package:gawwak_app/features/auth/presentation/screens/check_email_screen.dart';
import 'package:gawwak_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import 'main_shell.dart';
import 'package:gawwak_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:gawwak_app/features/hasadak/presentation/screens/hasadak_screen.dart';
import 'package:gawwak_app/features/hasadak/presentation/screens/hasadak_story_screen.dart';
class AppRoutes {
  AppRoutes._();
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const home = '/home';
  static const map = '/map';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const checkEmail = '/check-email';
  static const profile = '/profile';
  static const allVenues = '/all-venues';
  static const addPlace = '/add-place';
  static const venueDetailsPath = '/venues/:id';
  static const hasadak = '/hasadak';
  static const hasadakStory = '/hasadak/story';

  /// رابط صفحة المكان الواحد.
  static String venueDetails(String id) => '/venues/$id';

  /// رابط شاشة "شوف إيميلك" ومعاه الإيميل اللي بعتنا عليه.
  static String checkEmailWith(String email) =>
      '$checkEmail?email=${Uri.encodeQueryComponent(email)}';
}

final routerProvider = Provider<GoRouter>((ref) {
  // بيخلي الـ router يعيد الفحص كل ما حالة تسجيل الدخول تتغير
  final refresh = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  // ملاحظة: الاشتراك في أحداث الـ auth نفسه بقى جوه AuthNotifier،
  // عشان يبدأ بدري مع بداية التطبيق مش مع أول بناء للواجهة.

  return GoRouter(
    initialLocation: AppRoutes.signIn,
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;

      // مسار استعادة كلمة المرور بياخد الأولوية على أي تحويل تاني.
      if (ref.read(passwordRecoveryProvider)) {
        return location == AppRoutes.resetPassword
            ? null
            : AppRoutes.resetPassword;
      }
      final auth = ref.read(authNotifierProvider);

      // أول فتحة للتطبيق ولسه بنفحص الـ session: متحركش
      if (auth.isLoading && !auth.hasValue) return null;

      final loggedIn = auth.value != null;
      // شاشة الباسورد الجديدة مسموحة قبل تسجيل الدخول: لينك الاستعادة
      // بيوصل قبل ما الـ session تتفتح، ولو الحارس قفلها بيودّيه لشاشة الدخول.
      final inAuthPages =
          location == AppRoutes.signIn ||
          location == AppRoutes.signUp ||
          location == AppRoutes.forgotPassword ||
          location == AppRoutes.checkEmail ||
          location == AppRoutes.resetPassword;

      if (!loggedIn && !inAuthPages) return AppRoutes.signIn;
      // بنطرد من شاشات الدخول بس، مش من شاشة الباسورد الجديدة،
      // عشان الـ session اللي جاية من اللينك ما ترميهاش للهوم
      // قبل ما مسار الاستعادة يتعلّم.
      if (loggedIn && inAuthPages && location != AppRoutes.resetPassword) {
        return AppRoutes.home;
      }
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
      // شاشة "شوف إيميلك": بتتفتح بعد التسجيل لما الحساب يستنى تأكيد الإيميل.
      GoRoute(
        path: AppRoutes.checkEmail,
        builder: (context, state) => CheckEmailScreen(
          email: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.hasadak,
        builder: (context, state) => const HasadakScreen(),
      ),
      GoRoute(
        path: AppRoutes.hasadakStory,
        builder: (context, state) => const HasadakStoryScreen(),
      ),
      // الشاشات الرئيسية جوه إطار فيه الشريط اللي تحت (الرئيسية / الخريطة / حسابي).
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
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


