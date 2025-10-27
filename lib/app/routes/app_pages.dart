import 'package:get/get.dart';
import '../bindings/auth_binding.dart';
import '../routes/app_routes.dart';
import '../routes/middlewares/auth_guard.dart';
import '../../modules/splash/splash_view.dart';
import '../../modules/onboarding/onboarding_view.dart';
import '../../modules/auth/login_view.dart';
import '../../modules/auth/register_view.dart';
import '../../modules/home/home_view.dart';
import '../../modules/profile/profile_view.dart';

class AppPages {
  static final pages = [
    GetPage(name: Routes.splash, page: () => const SplashView()),
    GetPage(name: Routes.onboarding, page: () => const OnboardingView()),
    GetPage(name: Routes.login, page: () => const LoginView(), binding: AuthBinding()),
    GetPage(name: Routes.register, page: () => const RegisterView(), binding: AuthBinding()),
    GetPage(name: Routes.profile, page: () => const ProfileView()),
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      middlewares: [AuthGuard()],
      binding: AuthBinding(),
    ),
  ];
}