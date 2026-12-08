import 'package:ajyal/app/middlewares/auth_middleware.dart';
import 'package:ajyal/app/middlewares/guest_middleware.dart';
import 'package:ajyal/app/middlewares/role_middleware.dart';
import 'package:ajyal/app/navigation/app_menu.dart';
import 'package:ajyal/app/routes/app_pages.dart';
import 'package:ajyal/app/routes/app_routes.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  group('AuthMiddleware', () {
    test('signed out → login, and remembers the requested route', () {
      final auth = setUpApp();
      final r = AuthMiddleware().redirect(Routes.volunteers);
      expect(r?.name, Routes.login);
      expect(auth.takePendingRoute(), Routes.volunteers);
      expect(auth.takePendingRoute(), Routes.dashboard, reason: 'consumed');
    });

    test('token not restored yet → splash (no premature login)', () {
      setUpApp(tokenOnly: true);
      expect(AuthMiddleware().redirect(Routes.events)?.name, Routes.splash);
    });

    test('authenticated → continue', () {
      setUpApp(role: UserRole.volunteer);
      expect(AuthMiddleware().redirect(Routes.events), isNull);
    });

    test('public routes are never remembered as pending', () {
      final auth = setUpApp();
      AuthMiddleware().redirect(Routes.login);
      expect(auth.takePendingRoute(), Routes.dashboard);
    });
  });

  group('RoleMiddleware', () {
    test('wrong role → dashboard, allowed role → continue', () {
      setUpApp(role: UserRole.volunteer);
      expect(
        RoleMiddleware([UserRole.admin]).redirect(Routes.users)?.name,
        Routes.dashboard,
      );
      expect(
        RoleMiddleware([UserRole.volunteer]).redirect(Routes.myAssignments),
        isNull,
      );
    });

    test('defers to AuthMiddleware when signed out', () {
      setUpApp();
      expect(RoleMiddleware([UserRole.admin]).redirect(Routes.users), isNull);
    });
  });

  group('GuestMiddleware', () {
    test('signed in → dashboard; token only → splash; signed out → stay', () {
      setUpApp(role: UserRole.admin);
      expect(GuestMiddleware().redirect(Routes.login)?.name, Routes.dashboard);
      setUpApp(tokenOnly: true);
      expect(GuestMiddleware().redirect(Routes.login)?.name, Routes.splash);
      setUpApp();
      expect(GuestMiddleware().redirect(Routes.login), isNull);
    });
  });

  group('Redirect targets cannot loop', () {
    test('splash, login and dashboard never redirect to themselves', () {
      final byName = {for (final p in AppPages.pages) p.name: p};
      expect(byName[Routes.splash]!.middlewares ?? const [], isEmpty);
      // The dashboard is open to every role, so RoleMiddleware never
      // targets a page it would bounce from.
      expect(
        (byName[Routes.dashboard]!.middlewares ?? const [])
            .whereType<RoleMiddleware>(),
        isEmpty,
      );
    });

    test('every route except public ones is protected by AuthMiddleware', () {
      const public = {Routes.splash, Routes.login, Routes.register};
      for (final page in AppPages.pages) {
        if (public.contains(page.name)) continue;
        expect(
          (page.middlewares ?? const []).whereType<AuthMiddleware>(),
          isNotEmpty,
          reason: '${page.name} is unprotected',
        );
      }
    });

    test('the route table has all 27 pages plus the splash', () {
      expect(AppPages.pages, hasLength(28));
      expect(AppPages.pages.map((p) => p.name).toSet(), hasLength(28));
    });
  });

  group('AppMenu', () {
    List<String> routesFor(UserRole r) =>
        AppMenu.forRole(r).map((i) => i.route).toList();

    test('menus follow the role matrix', () {
      expect(
        routesFor(UserRole.admin),
        containsAll([Routes.users, Routes.activityLogs]),
      );
      expect(routesFor(UserRole.coordinator), isNot(contains(Routes.users)));
      expect(routesFor(UserRole.coordinator), contains(Routes.proposals));
      expect(
        routesFor(UserRole.volunteer),
        allOf(
          contains(Routes.myAssignments),
          isNot(contains(Routes.volunteers)),
          isNot(contains(Routes.proposals)),
          isNot(contains(Routes.assignments)),
        ),
      );
    });

    test('at least 7 modules are visible to staff', () {
      expect(routesFor(UserRole.coordinator).length, greaterThanOrEqualTo(7));
    });

    test('menu routes and route guards agree', () {
      final byName = {for (final p in AppPages.pages) p.name: p};
      for (final item in AppMenu.items) {
        final roleGuard = (byName[item.route]!.middlewares ?? const [])
            .whereType<RoleMiddleware>()
            .firstOrNull;
        final guarded = roleGuard?.allowed.toSet() ?? UserRole.values.toSet();
        expect(guarded, item.roles.toSet(), reason: item.route);
      }
    });

    test('sub-pages highlight their module', () {
      final staff = AppMenu.forRole(UserRole.admin);
      expect(
        AppMenu.matchRoute(Routes.initiativeDetails, staff)?.route,
        Routes.initiatives,
      );
      expect(
        AppMenu.matchRoute(Routes.assignmentsBulk, staff)?.route,
        Routes.assignments,
      );
      final vol = AppMenu.forRole(UserRole.volunteer);
      expect(
        AppMenu.matchRoute(Routes.myAssignments, vol)?.route,
        Routes.myAssignments,
      );
      expect(AppMenu.matchRoute('/unknown', vol), isNull);
    });
  });
}
