import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indo/app.dart';
import 'package:indo/core/network/paginated.dart';
import 'package:indo/core/storage/preferences.dart';
import 'package:indo/features/auth/data/auth_repository.dart';
import 'package:indo/features/auth/domain/app_user.dart';
import 'package:indo/features/projects/data/projects_repository.dart';
import 'package:indo/features/projects/domain/project.dart';
import 'package:indo/features/projects/domain/project_file.dart';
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

const _project = Project(
  id: 7,
  name: 'Yunusobod Residence',
  address: 'Toshkent, 19-kvartal',
  status: ProjectStatus.construction,
  filesCount: 1,
  foremen: [
    ProjectMember(id: 2, name: 'Sardor Usta', login: 'sardor', isActive: true),
  ],
);

FileVersion _version(int n, String note) => FileVersion(
  id: n,
  version: n,
  originalName: 'KR-1 v$n.pdf',
  extension: 'pdf',
  size: 1024 * 1024 * n,
  isImage: false,
  url: 'https://api.test/d/$n',
  downloadUrl: 'https://api.test/d/$n?download=1',
  note: note,
  uploadedBy: 'Admin User',
  createdAt: DateTime(2026, 11, n),
);

final _file = ProjectFile(
  id: 3,
  projectId: 7,
  category: FileCategory.structure,
  name: 'Karkas chizmalari',
  versionsCount: 2,
  latest: _version(2, 'Ustunlar kuchaytirildi'),
  versions: [_version(2, 'Ustunlar kuchaytirildi'), _version(1, 'Birinchi')],
);

Future<void> _pump(
  WidgetTester tester,
  AppUser user, {
  Size size = const Size(375, 812),
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final auth = _MockAuthRepository();
  when(auth.hasToken).thenAnswer((_) async => true);
  when(auth.me).thenAnswer((_) async => user);

  final projects = _MockProjectsRepository();
  when(
    () => projects.list(
      search: any(named: 'search'),
      status: any(named: 'status'),
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
    ),
  ).thenAnswer(
    (_) async => const Paginated(
      items: [_project],
      currentPage: 1,
      lastPage: 1,
      total: 1,
    ),
  );
  when(() => projects.get(7)).thenAnswer((_) async => _project);
  when(() => projects.files(7)).thenAnswer((_) async => [_file]);
  when(() => projects.file(7, 3)).thenAnswer((_) async => _file);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(auth),
        projectsRepositoryProvider.overrideWithValue(projects),
      ],
      retry: (_, _) => null,
      child: const IndoApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(ProjectStatus.design);
  });

  testWidgets('foreman opens own project, files and version history', (
    tester,
  ) async {
    await _pump(tester, _foreman);

    expect(find.text('Yunusobod Residence'), findsOneWidget);
    expect(find.text('Yangi obyekt'), findsNothing);

    await tester.tap(find.text('Yunusobod Residence'));
    await tester.pumpAndSettle();

    expect(find.text('Prorablar'), findsOneWidget);
    expect(find.text('Sardor Usta'), findsOneWidget);
    expect(find.text('Karkas chizmalari'), findsOneWidget);
    // Read-only for foremen.
    expect(find.text('Fayl yuklash'), findsNothing);
    expect(find.text('Boshqarish'), findsNothing);

    await tester.tap(find.text('Karkas chizmalari'));
    await tester.pumpAndSettle();

    expect(find.text('Versiyalar tarixi'), findsOneWidget);
    expect(find.text('Ustunlar kuchaytirildi'), findsOneWidget);
    expect(find.text('Birinchi'), findsOneWidget);
    expect(find.text('Joriy'), findsOneWidget);
    expect(find.text('Yangi versiyani yuklash'), findsNothing);
  });

  testWidgets('admin gets upload, assignment and new version actions', (
    tester,
  ) async {
    await _pump(tester, _admin);

    expect(find.text('Yangi obyekt'), findsOneWidget);

    await tester.tap(find.text('Yunusobod Residence'));
    await tester.pumpAndSettle();

    expect(find.text('Fayl yuklash'), findsOneWidget);
    expect(find.text('Boshqarish'), findsOneWidget);

    await tester.tap(find.text('Karkas chizmalari'));
    await tester.pumpAndSettle();

    expect(find.text('Yangi versiyani yuklash'), findsOneWidget);
  });

  testWidgets('desktop: sidebar, project grid and two-column detail', (
    tester,
  ) async {
    await _pump(tester, _admin, size: const Size(1440, 900));

    // Sidebar instead of the bottom bar; primary action in the header.
    expect(find.text('Obyektlar'), findsWidgets);
    expect(find.text('Odamlar'), findsOneWidget);
    expect(find.text('Yangi obyekt'), findsOneWidget);
    expect(find.text(_admin.name), findsOneWidget);

    await tester.tap(find.text('Yunusobod Residence'));
    await tester.pumpAndSettle();

    // Sidebar stays; overview and files are side by side.
    expect(find.text('Odamlar'), findsOneWidget);
    expect(find.text('Fayl yuklash'), findsOneWidget);
    expect(find.text('Boshqarish'), findsOneWidget);
    final files = tester.getTopLeft(find.text('Karkas chizmalari'));
    final foremen = tester.getTopLeft(find.text('Boshqarish'));
    expect(files.dx, greaterThan(foremen.dx));

    await tester.tap(find.text('Karkas chizmalari'));
    await tester.pumpAndSettle();
    expect(find.text('Yangi versiyani yuklash'), findsOneWidget);
  });

  testWidgets('iPad portrait uses the rail', (tester) async {
    await _pump(tester, _admin, size: const Size(820, 1180));

    expect(find.text('Yangi obyekt'), findsOneWidget);
    await tester.tap(find.text('Yunusobod Residence'));
    await tester.pumpAndSettle();
    expect(find.text('Fayl yuklash'), findsOneWidget);
  });
}
