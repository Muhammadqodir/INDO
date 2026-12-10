import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/models.dart';
import '../core/session.dart';
import '../features/auth/change_password_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/splash_page.dart';
import '../features/cameras/camera_full_page.dart';
import '../features/cameras/cameras_page.dart';
import '../features/client/home_page.dart';
import '../features/files/file_detail_page.dart';
import '../features/files/files_page.dart';
import '../features/finance/finance_page.dart';
import '../features/manager/cameras_admin_page.dart';
import '../features/manager/expense_form_page.dart';
import '../features/manager/people_page.dart';
import '../features/manager/project_form_page.dart';
import '../features/manager/project_page.dart';
import '../features/manager/projects_page.dart';
import '../features/notifications/notifications_page.dart';
import '../features/profile/profile_page.dart';
import '../features/stages/stages_page.dart';
import '../ui/transitions.dart';
import 'shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

int _id(GoRouterState s, [String name = 'id']) => int.parse(s.pathParameters[name]!);

Page<void> _modal(Widget child) => MaterialPage(fullscreenDialog: true, child: child);

/// Tab branches fade between each other instead of switching instantly.
Widget _tabs(BuildContext context, StatefulNavigationShell shell, List<Widget> children) => TabSwitcher(index: shell.currentIndex, children: children);

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ValueNotifier<AuthState>(ref.read(authProvider));
  ref.listen(authProvider, (_, next) => auth.value = next);
  ref.onDispose(auth.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final a = auth.value;
      final loc = state.matchedLocation;
      if (a.status == AuthStatus.unknown) return loc == '/splash' ? null : '/splash';
      if (a.status == AuthStatus.signedOut) return loc == '/login' ? null : '/login';
      final user = a.user!;
      if (user.mustChangePassword) return loc == '/password' ? null : '/password';
      final home = user.isManager ? '/m/projects' : '/c/home';
      if (const ['/splash', '/login', '/password', '/'].contains(loc)) return home;
      if (user.isManager != loc.startsWith('/m/')) return home;
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/password', builder: (_, _) => const ChangePasswordPage(forced: true)),

      // ---- Client: Asosiy, Fayllar, Moliya, Bosqichlar, Kamera.
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell: shell, manager: false),
        navigatorContainerBuilder: _tabs,
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/c/home',
                builder: (_, _) => const ClientHomePage(),
                routes: [
                  GoRoute(path: 'notifications', builder: (_, _) => const NotificationsPage()),
                  GoRoute(path: 'profile', builder: (_, _) => const ProfilePage()),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/c/files',
                builder: (_, _) => const ClientFilesPage(),
                routes: [
                  GoRoute(
                    path: ':fileId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => FileDetailPage(fileId: _id(s, 'fileId')),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/c/finance', builder: (_, _) => const ClientFinancePage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/c/stages', builder: (_, _) => const ClientStagesPage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/c/cameras',
                builder: (_, _) => const ClientCamerasPage(),
                routes: [
                  GoRoute(
                    path: 'full/:serial',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => CameraFullPage(serial: s.pathParameters['serial']!, projectId: int.tryParse(s.uri.queryParameters['project'] ?? '')),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // ---- Manager: Loyihalar, Kameralar, (+), Odamlar, Profil.
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell: shell, manager: true),
        navigatorContainerBuilder: _tabs,
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/m/projects',
                builder: (_, _) => const ProjectsPage(),
                routes: [
                  GoRoute(path: 'new', parentNavigatorKey: rootNavigatorKey, pageBuilder: (_, _) => _modal(const ProjectFormPage())),
                  GoRoute(
                    path: ':id',
                    builder: (_, s) => ProjectPage(projectId: _id(s)),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, s) => _modal(ProjectFormPage(projectId: _id(s))),
                      ),
                      GoRoute(
                        path: 'stages',
                        builder: (_, s) => ManagerStagesPage(projectId: _id(s)),
                      ),
                      GoRoute(
                        path: 'finance',
                        builder: (_, s) => ManagerFinancePage(projectId: _id(s)),
                      ),
                      GoRoute(
                        path: 'expense',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, s) => _modal(ExpenseFormPage(projectId: _id(s), expense: s.extra is Expense ? s.extra! as Expense : null)),
                      ),
                      GoRoute(
                        path: 'files',
                        builder: (_, s) => ManagerFilesPage(projectId: _id(s)),
                        routes: [
                          GoRoute(
                            path: ':fileId',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (_, s) => FileDetailPage(fileId: _id(s, 'fileId')),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'cameras',
                        builder: (_, s) => ProjectCamerasPage(projectId: _id(s)),
                      ),
                      GoRoute(
                        path: 'cameras/:serial',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, s) => CameraFullPage(serial: s.pathParameters['serial']!, projectId: _id(s)),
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
                path: '/m/cameras',
                builder: (_, _) => const CamerasAdminPage(),
                routes: [
                  GoRoute(
                    path: ':serial',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => CameraFullPage(serial: s.pathParameters['serial']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/m/people', builder: (_, _) => const PeoplePage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/m/profile', builder: (_, _) => const ProfilePage())],
          ),
        ],
      ),
    ],
  );
});
