import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indo/app.dart';
import 'package:indo/core/network/api_exception.dart';
import 'package:indo/core/storage/preferences.dart';
import 'package:indo/features/auth/data/auth_repository.dart';
import 'package:indo/features/auth/domain/app_user.dart';
import 'package:indo/core/network/paginated.dart';
import 'package:indo/features/projects/data/projects_repository.dart';
import 'package:indo/features/projects/domain/project.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockProjectsRepository extends Mock implements ProjectsRepository {}

const _admin = AppUser(
  id: 1,
  name: 'Admin User',
  login: 'admin',
  role: UserRole.admin,
  isActive: true,
);

const _foreman = AppUser(
  id: 2,
  name: 'Sardor Usta',
  login: 'sardor',
  role: UserRole.foreman,
  isActive: true,
);

Future<void> _pumpApp(
  WidgetTester tester,
  AuthRepository repo, [
  ProjectsRepository? projects,
]) async {
  const size = Size(375, 812);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(repo),
        projectsRepositoryProvider.overrideWithValue(
          projects ?? _emptyProjects(),
        ),
      ],
      retry: (_, _) => null,
      child: const IndoApp(),
    ),
  );
  await tester.pumpAndSettle();
}

ProjectsRepository _emptyProjects() {
  final repo = _MockProjectsRepository();
  when(
    () => repo.list(
      search: any(named: 'search'),
      status: any(named: 'status'),
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
    ),
  ).thenAnswer(
    (_) async => const Paginated<Project>(
      items: [],
      currentPage: 1,
      lastPage: 1,
      total: 0,
    ),
  );
  return repo;
}

void main() {
  setUpAll(() => registerFallbackValue(ProjectStatus.design));

  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late _MockAuthRepository repo;

  setUp(() {
    repo = _MockAuthRepository();
    when(() => repo.hasToken()).thenAnswer((_) async => false);
  });

  testWidgets('signed-out user lands on the Uzbek login screen', (
    tester,
  ) async {
    await _pumpApp(tester, repo);

    expect(find.text('Tizimga kirish'), findsOneWidget);
    expect(find.text('Kirish'), findsOneWidget);
  });

  testWidgets('wrong password shows the server message', (tester) async {
    when(() => repo.login(login: 'admin', password: 'nope')).thenThrow(
      const ValidationException('x', {
        'login': ['Login yoki parol noto‘g‘ri.'],
      }),
    );
    await _pumpApp(tester, repo);

    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'nope');
    await tester.tap(find.text('Kirish'));
    await tester.pumpAndSettle();

    expect(find.text('Login yoki parol noto‘g‘ri.'), findsOneWidget);
  });

  testWidgets('admin signs in and sees the projects, people and more tabs', (
    tester,
  ) async {
    when(() => repo.login(login: 'admin', password: 'secret-123'))
        .thenAnswer((_) async => _admin);
    await _pumpApp(tester, repo);

    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret-123');
    await tester.tap(find.text('Kirish'));
    await tester.pumpAndSettle();

    expect(find.text('Birinchi obyektni qo‘shing'), findsOneWidget);
    expect(find.text('Yangi obyekt'), findsOneWidget);
    for (final tab in ['Obyektlar', 'Odamlar', 'Yana']) {
      expect(find.text(tab), findsWidgets);
    }
  });

  testWidgets('restored foreman session has no People tab', (tester) async {
    when(() => repo.hasToken()).thenAnswer((_) async => true);
    when(() => repo.me()).thenAnswer((_) async => _foreman);
    await _pumpApp(tester, repo);

    expect(find.text('Obyektlar'), findsWidgets);
    expect(find.text('Odamlar'), findsNothing);
  });

  testWidgets('offline start shows retry', (tester) async {
    when(() => repo.hasToken()).thenAnswer((_) async => true);
    when(() => repo.me()).thenThrow(const NetworkException());
    await _pumpApp(tester, repo);

    expect(find.text('Qayta urinish'), findsOneWidget);
  });

  testWidgets('foreman cannot open People by URL', (tester) async {
    when(() => repo.hasToken()).thenAnswer((_) async => true);
    when(() => repo.me()).thenAnswer((_) async => _foreman);
    await _pumpApp(tester, repo);

    final context = tester.element(find.byType(Scaffold).first);
    GoRouter.of(context).go('/people');
    await tester.pumpAndSettle();

    expect(find.text('Hali obyekt biriktirilmagan'), findsOneWidget);
    expect(find.text('Yangi obyekt'), findsNothing);
  });
}
