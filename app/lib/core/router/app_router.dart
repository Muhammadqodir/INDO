import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/more/presentation/more_page.dart';
import '../../features/projects/presentation/file_detail_page.dart';
import '../../features/projects/presentation/project_detail_page.dart';
import '../../features/projects/presentation/projects_page.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/users/presentation/people_page.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const projects = '/projects';
  static const people = '/people';
  static const more = '/more';
}

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever auth state changes, without rebuilding the router.
  final authChanges = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => authChanges.value++);
  ref.onDispose(authChanges.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.projects,
    refreshListenable: authChanges,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final isGate = location == Routes.splash || location == Routes.login;

      // Remember where the user was heading, so a reload or a sign-in
      // brings them back there instead of to the first tab.
      final from = isGate
          ? state.uri.queryParameters['from']
          : state.uri.toString();
      String gate(String path) => Uri(
        path: path,
        queryParameters: from == null || from == Routes.projects
            ? null
            : {'from': from},
      ).toString();

      // Session still restoring, or the server was unreachable.
      if (auth.hasError || !auth.hasValue) {
        return location == Routes.splash ? null : gate(Routes.splash);
      }

      final user = auth.value;
      if (user == null) {
        return location == Routes.login ? null : gate(Routes.login);
      }

      if (isGate) {
        return from != null && from.startsWith('/') ? from : Routes.projects;
      }
      if (location.startsWith(Routes.people) && !user.isAdmin) {
        return Routes.projects;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, state, shell) =>
            AppShell(shell: shell, detail: state.uri.pathSegments.length > 1),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.projects,
                builder: (_, _) => const ProjectsPage(),
                routes: [
                  // Detail screens stay inside the shell, so the tab bar /
                  // sidebar remains; they bring their own app bar.
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => ProjectDetailPage(
                      projectId: int.parse(state.pathParameters['id']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'files/:fileId',
                        builder: (_, state) => FileDetailPage(
                          projectId: int.parse(state.pathParameters['id']!),
                          fileId: int.parse(state.pathParameters['fileId']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.people,
                builder: (_, _) => const PeoplePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.more, builder: (_, _) => const MorePage()),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
