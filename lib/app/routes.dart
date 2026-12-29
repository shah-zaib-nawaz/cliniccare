import 'package:go_router/go_router.dart';
import '../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../screens/admin/admin_shell.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/doctor/doctor_shell.dart';
import '../screens/receptionist/receptionist_shell.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String admin = '/admin';
  static const String doctor = '/doctor';
  static const String receptionist = '/receptionist';

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: splash,
      refreshListenable: authProvider,
      redirect: (context, state) {
        final loc = state.matchedLocation;

        if (!authProvider.isInitialized) {
          return loc == splash ? null : splash;
        }

        if (!authProvider.isAuthenticated) {
          return loc == login ? null : login;
        }

        final targetHome = _homeForRole(authProvider.role);

        if (loc == splash || loc == login) {
          return targetHome;
        }

        // Strict role-based route guard
        if (loc.startsWith(admin) && authProvider.role != UserRoles.admin) {
          return targetHome;
        }
        if (loc.startsWith(doctor) && authProvider.role != UserRoles.doctor) {
          return targetHome;
        }
        if (loc.startsWith(receptionist) &&
            authProvider.role != UserRoles.receptionist) {
          return targetHome;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: splash,
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: login,
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: admin,
          builder: (_, __) => const AdminShell(),
        ),
        GoRoute(
          path: doctor,
          builder: (_, __) => const DoctorShell(),
        ),
        GoRoute(
          path: receptionist,
          builder: (_, __) => const ReceptionistShell(),
        ),
      ],
    );
  }

  static String _homeForRole(String? role) {
    switch (role) {
      case UserRoles.admin:
        return admin;
      case UserRoles.doctor:
        return doctor;
      case UserRoles.receptionist:
        return receptionist;
      default:
        return login;
    }
  }
}
