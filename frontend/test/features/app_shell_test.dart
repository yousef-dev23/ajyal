import 'package:ajyal/app/ajyal_app.dart';
import 'package:ajyal/app/routes/app_routes.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:ajyal/features/auth/views/login_view.dart';
import 'package:ajyal/features/settings/views/settings_view.dart';
import 'package:ajyal/shared/widgets/module_pending_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../helpers.dart';

Future<void> _pumpAt(WidgetTester tester, Size size, String route) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(AjyalApp(initialRoute: route));
  await tester.pumpAndSettle();
}

const _phone = Size(360, 740);
const _tablet = Size(800, 1000);
const _desktop = Size(1440, 900);

void main() {
  group('Login', () {
    testWidgets('empty submit shows client-side validation, no request', (
      tester,
    ) async {
      setUpApp();
      await _pumpAt(tester, _phone, Routes.login);

      await tester.tap(find.text('Sign in').last);
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsNWidgets(2));
    });

    testWidgets('invalid email is reported', (tester) async {
      setUpApp();
      await _pumpAt(tester, _phone, Routes.login);

      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
      await tester.tap(find.text('Sign in').last);
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    for (final lang in ['ar', 'en']) {
      for (final size in [_phone, _tablet, _desktop]) {
        testWidgets(
          'renders without overflow ($lang, ${size.width.toInt()}px)',
          (tester) async {
            setUpApp(lang: lang);
            await _pumpAt(tester, size, Routes.login);
            expect(find.byType(LoginView), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('Arabic lays the page out right-to-left', (tester) async {
      setUpApp(lang: 'ar');
      await _pumpAt(tester, _phone, Routes.login);
      final dir = Directionality.of(tester.element(find.byType(LoginView)));
      expect(dir, TextDirection.rtl);
      expect(find.text('تسجيل الدخول'), findsWidgets);
    });
  });

  group('Guards in the running app', () {
    testWidgets('signed-out user opening a protected route lands on login', (
      tester,
    ) async {
      setUpApp();
      await _pumpAt(tester, _phone, Routes.initiatives);
      expect(find.byType(LoginView), findsOneWidget);
    });

    testWidgets('volunteer opening an admin route is sent to the dashboard', (
      tester,
    ) async {
      setUpApp(role: UserRole.volunteer);
      await _pumpAt(tester, _desktop, Routes.users);
      expect(Get.currentRoute, Routes.dashboard);
      expect(find.byType(ModulePendingView), findsOneWidget);
    });

    testWidgets('signed-in user opening login is sent to the dashboard', (
      tester,
    ) async {
      setUpApp(role: UserRole.coordinator);
      await _pumpAt(tester, _phone, Routes.login);
      expect(Get.currentRoute, Routes.dashboard);
    });
  });

  group('Responsive shell', () {
    for (final lang in ['ar', 'en']) {
      for (final size in [_phone, _tablet, _desktop]) {
        testWidgets('settings page ($lang, ${size.width.toInt()}px)', (
          tester,
        ) async {
          setUpApp(role: UserRole.admin, lang: lang);
          await _pumpAt(tester, size, Routes.settings);
          expect(find.byType(SettingsView), findsOneWidget);
          expect(tester.takeException(), isNull);

          if (size == _phone) {
            expect(find.byType(NavigationBar), findsOneWidget);
          } else if (size == _tablet) {
            expect(find.byType(NavigationRail), findsOneWidget);
          } else {
            expect(find.byType(NavigationRail), findsNothing);
            expect(find.byType(NavigationBar), findsNothing);
          }
        });
      }
    }

    testWidgets('volunteer menu hides staff modules', (tester) async {
      setUpApp(role: UserRole.volunteer);
      await _pumpAt(tester, _desktop, Routes.settings);
      expect(find.text('My assignments'), findsOneWidget);
      expect(find.text('Volunteers'), findsNothing);
      expect(find.text('Users'), findsNothing);
    });

    testWidgets('Arabic shell is right-to-left with Arabic menu', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin, lang: 'ar');
      await _pumpAt(tester, _desktop, Routes.settings);
      expect(
        Directionality.of(tester.element(find.byType(SettingsView))),
        TextDirection.rtl,
      );
      expect(find.text('المتطوعون'), findsOneWidget);
    });

    testWidgets('admin menu shows administration', (tester) async {
      setUpApp(role: UserRole.admin);
      await _pumpAt(tester, _desktop, Routes.settings);
      expect(find.text('Users'), findsOneWidget);
      expect(find.text('Activity logs'), findsOneWidget);
    });
  });
}
