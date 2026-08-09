import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/models/user.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/placeholder_home_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/requests/presentation/screens/request_detail_screen.dart';
import '../../features/resident/data/models/maintenance_request.dart';
import '../../features/resident/presentation/screens/add_request_screen.dart';
import '../../features/resident/presentation/screens/resident_home_screen.dart';
import '../../features/technician/presentation/screens/technician_home_screen.dart';
import '../navigation/navigation_service.dart';

/// Picks the post-login/register destination based on the backend roles on
/// [user]. Falls back to [PlaceholderHomeScreen] for roles without a
/// dedicated home screen yet.
String postLoginRoute(User? user) {
  final roles = user?.roles ?? const [];
  if (roles.contains('Resident')) return '/resident/home';
  if (roles.contains('MaintenanceWorker')) return '/technician/home';
  return '/home';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // Fallback post-login destination for roles without a dedicated home
      // screen yet (e.g. SuperAdmin, ComplexAdmin, SupportAgent).
      GoRoute(
        path: '/home',
        builder: (context, state) => const PlaceholderHomeScreen(),
      ),
      GoRoute(
        path: '/resident/home',
        builder: (context, state) => const ResidentHomeScreen(),
      ),
      GoRoute(
        path: '/resident/add-request',
        builder: (context, state) => const AddRequestScreen(),
      ),
      GoRoute(
        path: '/resident/profile',
        builder: (context, state) => const ProfileScreen(
          homeRoute: '/resident/home',
          profileRoute: '/resident/profile',
        ),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/technician/home',
        builder: (context, state) => const TechnicianHomeScreen(),
      ),
      GoRoute(
        path: '/technician/profile',
        builder: (context, state) => const ProfileScreen(
          homeRoute: '/technician/home',
          profileRoute: '/technician/profile',
        ),
      ),
      GoRoute(
        path: '/requests/:publicId',
        builder: (context, state) =>
            RequestDetailScreen(request: state.extra as MaintenanceRequest),
      ),
    ],
  );
});
