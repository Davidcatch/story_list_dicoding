import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../provider/auth_provider.dart';
import '../ui/pages/login_page.dart';
import '../ui/pages/register_page.dart';
import '../ui/pages/home_page.dart';
import '../ui/pages/detail_page.dart';
import '../ui/pages/add_story_page.dart';

class MyRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isLoggedIn = authProvider.state == AuthState.authenticated;
        final isLoggingIn = state.matchedLocation == '/login';
        final isRegistering = state.matchedLocation == '/register';

        if (!authProvider.isInit) return null;

        if (!isLoggedIn) {
          if (isLoggingIn || isRegistering) return null;
          return '/login';
        }

        if (isLoggedIn && (isLoggingIn || isRegistering)) {
          return '/';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomePage(),
          routes: [
            GoRoute(
              path: 'detail/:id',
              builder: (context, state) => DetailPage(id: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'add',
              builder: (context, state) => const AddStoryPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),
      ],
    );
  }
}
