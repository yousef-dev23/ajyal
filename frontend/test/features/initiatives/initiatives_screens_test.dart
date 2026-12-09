import 'dart:async';

import 'package:ajyal/app/ajyal_app.dart';
import 'package:ajyal/app/routes/app_routes.dart';
import 'package:ajyal/core/api/api_exception.dart';
import 'package:ajyal/core/controllers/paginated_list_controller.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:ajyal/features/initiatives/controllers/initiative_form_controller.dart';
import 'package:ajyal/features/initiatives/controllers/initiatives_list_controller.dart';
import 'package:ajyal/features/initiatives/models/initiative.dart';
import 'package:ajyal/features/initiatives/views/initiative_details_view.dart';
import 'package:ajyal/features/initiatives/views/initiative_form_view.dart';
import 'package:ajyal/features/initiatives/views/initiatives_list_view.dart';
import 'package:ajyal/features/initiatives/widgets/initiative_widgets.dart';
import 'package:ajyal/shared/widgets/list/list_controls.dart';
import 'package:ajyal/shared/widgets/list/list_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../../helpers.dart';

Finder get _searchInput => find.descendant(
  of: find.byType(ListSearchField),
  matching: find.byType(TextField),
);

/// Items on the current page (the grid builds only the visible cards).
List<Initiative> get _pageItems => Get.find<InitiativesListController>().items;

Future<void> _waitDebounce(WidgetTester tester) async {
  await tester.pump(
    PaginatedListController.searchDebounce + const Duration(milliseconds: 50),
  );
  await tester.pumpAndSettle();
}

/// Fills every required create-form field with valid values.
Future<void> _fillValidForm(
  WidgetTester tester, {
  String title = 'Clean Water Points',
}) async {
  final c = Get.find<InitiativeFormController>();
  await tester.enterText(find.widgetWithText(TextFormField, 'Title *'), title);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Description *'),
    'Install and maintain clean water points for displaced families.',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Location *'),
    'Deir al-Balah',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Target beneficiaries *'),
    '٣٠٠', // Arabic-Indic digits are accepted
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Budget (USD) *'),
    '2500',
  );
  c.category.value = InitiativeCategory.water;
  c.organizationId.value = 'org-1';
  c.setStartDate(DateTime(2027, 1, 10));
  await tester.pumpAndSettle();
}

/// Taps a form button: drops keyboard focus first (a focused field
/// scrolls itself back into view), then scrolls the button on screen.
Future<void> _tapSave(WidgetTester tester, String label) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final button = find.text(label).last;
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
}

/// Lets the success/failure snackbar appear. Check it before any
/// pumpAndSettle: the snackbar's pulsing icon keeps frames coming, so
/// settling only finishes once it has closed again.
Future<void> _pumpSnackbar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('Initiatives list', () {
    testWidgets('admin sees the first page, total and a create button', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      expect(find.byType(InitiativesListView), findsOneWidget);
      expect(_pageItems, hasLength(10));
      expect(find.byType(InitiativeCard), findsWidgets);
      expect(find.text('14 initiatives'), findsOneWidget);
      expect(find.text('New initiative'), findsOneWidget);
      expect(find.text('Showing 1–10 of 14'), findsOneWidget);
    });

    testWidgets('volunteers only see active initiatives and cannot create', (
      tester,
    ) async {
      setUpApp(role: UserRole.volunteer);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      expect(find.text('New initiative'), findsNothing);
      expect(find.text('Mobile First-Aid Points'), findsNothing); // draft
      expect(find.text('Status'), findsNothing, reason: 'no status filter');
      final cards = tester.widgetList<InitiativeCard>(
        find.byType(InitiativeCard),
      );
      expect(
        cards.every((c) => c.initiative.status == InitiativeStatus.active),
        isTrue,
      );
    });

    testWidgets('shows a loading state until the first page arrives', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin);
      final repo = useTestInitiatives()..gate = Completer<void>();
      tester.view.physicalSize = desktopSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // No pumpAndSettle: the spinner animates until the data arrives.
      await tester.pumpWidget(const AjyalApp(initialRoute: Routes.initiatives));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      expect(find.byType(InitiativeCard), findsNothing);

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(InitiativeCard), findsWidgets);
    });

    testWidgets('a failed load shows the error and retry recovers', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin);
      final repo = useTestInitiatives()
        ..listError = const ApiException('Server unavailable');
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      expect(find.text('Server unavailable'), findsOneWidget);
      expect(find.byType(InitiativeCard), findsNothing);

      repo.listError = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byType(InitiativeCard), findsWidgets);
      expect(find.text('Server unavailable'), findsNothing);
    });

    testWidgets('empty data shows the role-specific empty state', (
      tester,
    ) async {
      setUpApp(role: UserRole.coordinator);
      useTestInitiatives(TestInitiativesRepository(seed: const []));
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      expect(find.text('No initiatives yet'), findsOneWidget);
      expect(
        find.textContaining('Create the first initiative'),
        findsOneWidget,
      );
      expect(find.byType(InitiativeCard), findsNothing);
      expect(find.textContaining('Showing'), findsNothing);
    });

    testWidgets('search is debounced, then clear filters restores the list', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin);
      final repo = useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);
      final before = repo.queries.length;

      await tester.enterText(_searchInput, 'mawasi');
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.queries, hasLength(before), reason: 'still typing');
      await _waitDebounce(tester);

      expect(repo.queries, hasLength(before + 1));
      expect(repo.queries.last.search, 'mawasi');
      expect(find.byType(InitiativeCard), findsNWidgets(2));
      expect(find.byType(InputChip), findsOneWidget); // search chip

      await tester.enterText(_searchInput, 'zzz-nothing');
      await _waitDebounce(tester);
      expect(find.byType(InitiativeCard), findsNothing);
      expect(find.text('Clear filters'), findsWidgets);

      await tester.tap(find.text('Clear filters').last);
      await _waitDebounce(tester);
      expect(_pageItems, hasLength(10));
      expect(tester.widget<TextField>(_searchInput).controller!.text, isEmpty);
    });

    testWidgets('choosing a category filter narrows the list and adds a chip', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin);
      final repo = useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      await tester.tap(find.widgetWithText(FilterDropdown, 'Category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Water').last);
      await tester.pumpAndSettle();

      expect(repo.queries.last.filters, {'category': 'WATER'});
      expect(repo.queries.last.page, 1);
      final cards = tester.widgetList<InitiativeCard>(
        find.byType(InitiativeCard),
      );
      expect(cards, isNotEmpty);
      expect(
        cards.every((c) => c.initiative.category == InitiativeCategory.water),
        isTrue,
      );
      expect(find.byType(InputChip), findsOneWidget);

      // Removing the chip removes the filter.
      await tester.tap(find.byTooltip('Remove filter'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.filters, isEmpty);
      expect(_pageItems, hasLength(10));
    });

    testWidgets('pagination moves between pages', (tester) async {
      setUpApp(role: UserRole.admin);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      await tester.tap(find.byTooltip('Next page'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 11–14 of 14'), findsOneWidget);
      expect(_pageItems, hasLength(4));

      await tester.tap(find.byTooltip('Previous page'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 1–10 of 14'), findsOneWidget);
    });

    testWidgets('phone layout puts filters in a sheet', (tester) async {
      setUpApp(role: UserRole.admin);
      useTestInitiatives();
      await pumpAppAt(tester, phoneSize, Routes.initiatives);

      expect(find.byType(FilterDropdown), findsNothing);
      await tester.tap(find.text('Filters'));
      await tester.pumpAndSettle();
      expect(find.byType(FilterDropdown), findsNWidgets(3));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Initiative details', () {
    testWidgets('tapping a card opens its details', (tester) async {
      setUpApp(role: UserRole.volunteer);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      await tester.tap(find.text('Water for Al-Mawasi'));
      await tester.pumpAndSettle();

      expect(find.byType(InitiativeDetailsView), findsOneWidget);
      expect(find.text('About this initiative'), findsOneWidget);
      expect(find.text('1,200'), findsOneWidget); // beneficiaries
      expect(find.text('Rana Abu Shaban'), findsOneWidget);
      // Volunteers get no management actions.
      expect(find.text('Edit initiative'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('a coordinator can edit their own initiative but not delete', (
      tester,
    ) async {
      setUpApp(role: UserRole.coordinator, userId: 'coord-1');
      useTestInitiatives();
      await pumpAppAt(
        tester,
        desktopSize,
        Routes.initiativeDetailsFor('ini-01'),
      );
      expect(find.text('Edit initiative'), findsOneWidget);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('a coordinator cannot edit someone else\'s initiative', (
      tester,
    ) async {
      setUpApp(role: UserRole.coordinator, userId: 'coord-2');
      useTestInitiatives();
      await pumpAppAt(
        tester,
        desktopSize,
        Routes.initiativeDetailsFor('ini-01'),
      );
      expect(find.text('Water for Al-Mawasi'), findsOneWidget);
      expect(find.text('Edit initiative'), findsNothing);
    });

    testWidgets('an unknown id shows the not-found state', (tester) async {
      setUpApp(role: UserRole.admin);
      useTestInitiatives();
      await pumpAppAt(
        tester,
        desktopSize,
        Routes.initiativeDetailsFor('does-not-exist'),
      );
      expect(find.text('Initiative not found'), findsOneWidget);
      await tester.tap(find.text('Back to initiatives'));
      await tester.pumpAndSettle();
      expect(find.byType(InitiativesListView), findsOneWidget);
    });

    testWidgets('admin deletes after confirming and returns to the list', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);
      Get.toNamed<void>(Routes.initiativeDetailsFor('ini-01'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this initiative?'), findsOneWidget);

      // Cancelling keeps it.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(InitiativeDetailsView), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(InitiativesListView), findsOneWidget);
      expect(_pageItems.any((i) => i.id == 'ini-01'), isFalse);
      expect(find.text('13 initiatives'), findsOneWidget);
      await settleSnackbars(tester);
    });
  });

  group('Initiative form', () {
    testWidgets('empty submit shows validation and sends nothing', (
      tester,
    ) async {
      setUpApp(role: UserRole.coordinator);
      final repo = useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiativeForm);

      expect(find.byType(InitiativeFormView), findsOneWidget);
      await _tapSave(tester, 'Create initiative');
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsWidgets);
      expect(repo.createCalls, 0);
      await settleSnackbars(tester);
    });

    testWidgets('end date before start date is rejected', (tester) async {
      setUpApp(role: UserRole.coordinator);
      final repo = useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiativeForm);
      await _fillValidForm(tester);

      final c = Get.find<InitiativeFormController>();
      c.setEndDate(DateTime(2027, 1, 5));
      await tester.pumpAndSettle();
      await _tapSave(tester, 'Create initiative');
      await tester.pumpAndSettle();

      expect(
        find.text('End date cannot be before the start date'),
        findsOneWidget,
      );
      expect(repo.createCalls, 0);

      // Same-day end is fine.
      c.setEndDate(DateTime(2027, 1, 10));
      await tester.pumpAndSettle();
      expect(c.validateEndDate(c.endDate.value), isNull);
      await settleSnackbars(tester);
    });

    testWidgets('double-tapping save creates exactly one initiative', (
      tester,
    ) async {
      setUpApp(role: UserRole.coordinator, userId: 'coord-1');
      final repo = useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiativeForm);
      await _fillValidForm(tester);

      repo.gate = Completer<void>();
      await _tapSave(tester, 'Create initiative');
      await tester.pump();
      // The button now shows progress and ignores further taps.
      final c = Get.find<InitiativeFormController>();
      expect(c.isSaving.value, isTrue);
      await c.save();
      await c.save();
      expect(repo.createCalls, 1);

      repo.gate!.complete();
      await _pumpSnackbar(tester);
      expect(find.text('Initiative created'), findsOneWidget);
      await tester.pumpAndSettle();

      // Lands on the new initiative's details page.
      expect(find.byType(InitiativeDetailsView), findsOneWidget);
      expect(find.text('Clean Water Points'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);
      await settleSnackbars(tester);
    });

    testWidgets('a new initiative appears in the list', (tester) async {
      setUpApp(role: UserRole.admin);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);

      await tester.tap(find.text('New initiative'));
      await tester.pumpAndSettle();
      await _fillValidForm(tester, title: 'Neighbourhood Bakery Support');
      await _tapSave(tester, 'Create initiative');
      await tester.pumpAndSettle();
      expect(find.byType(InitiativeDetailsView), findsOneWidget);

      await settleSnackbars(tester);
      Get.back<void>();
      await tester.pumpAndSettle();
      final list = Get.find<InitiativesListController>();
      expect(list.total.value, 15);
      expect(find.text('Neighbourhood Bakery Support'), findsOneWidget);
    });

    testWidgets('edit is prefilled and saving updates the details', (
      tester,
    ) async {
      setUpApp(role: UserRole.admin);
      final repo = useTestInitiatives();
      await pumpAppAt(
        tester,
        desktopSize,
        Routes.initiativeDetailsFor('ini-01'),
      );

      await tester.tap(find.text('Edit initiative'));
      await tester.pumpAndSettle();
      expect(find.byType(InitiativeFormView), findsOneWidget);

      final titleField = find.widgetWithText(TextFormField, 'Title *');
      expect(
        tester.widget<TextFormField>(titleField).controller!.text,
        'Water for Al-Mawasi',
      );
      final c = Get.find<InitiativeFormController>();
      expect(c.isDirty, isFalse);
      expect(c.category.value, InitiativeCategory.water);
      expect(c.statusOptions, InitiativeStatus.values);

      await tester.enterText(titleField, 'Water for Al-Mawasi (Phase 2)');
      expect(c.isDirty, isTrue);
      await _tapSave(tester, 'Save changes');
      await _pumpSnackbar(tester);
      expect(find.text('Initiative updated'), findsOneWidget);
      await tester.pumpAndSettle();

      expect(repo.updateCalls, 1);
      expect(find.byType(InitiativeDetailsView), findsOneWidget);
      expect(find.text('Water for Al-Mawasi (Phase 2)'), findsOneWidget);
      // Coordinates are kept although the form does not edit them.
      expect((await repo.inner.getById('ini-01')).latitude, 31.34);
      await settleSnackbars(tester);
    });

    testWidgets('cancelling with unsaved changes asks first', (tester) async {
      setUpApp(role: UserRole.admin);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);
      await tester.tap(find.text('New initiative'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title *'),
        'Draft idea',
      );
      await _tapSave(tester, 'Cancel');
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Cancel').last); // keep editing
      await tester.pumpAndSettle();
      expect(find.byType(InitiativeFormView), findsOneWidget);

      await _tapSave(tester, 'Cancel');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(InitiativesListView), findsOneWidget);
    });

    testWidgets('volunteers cannot open the form', (tester) async {
      setUpApp(role: UserRole.volunteer);
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiativeForm);
      expect(find.byType(InitiativeFormView), findsNothing);
    });
  });

  group('Responsive and localized', () {
    final screens = {
      'list': Routes.initiatives,
      'details': Routes.initiativeDetailsFor('ini-01'),
      'form': Routes.initiativeEditFor('ini-01'),
    };
    for (final lang in ['en', 'ar']) {
      for (final size in [phoneSize, tabletSize, desktopSize]) {
        for (final entry in screens.entries) {
          testWidgets(
            '${entry.key} ($lang, ${size.width.toInt()}px) has no overflow',
            (tester) async {
              setUpApp(role: UserRole.admin, lang: lang);
              useTestInitiatives();
              await pumpAppAt(tester, size, entry.value);
              expect(tester.takeException(), isNull);

              final page = switch (entry.key) {
                'list' => find.byType(InitiativesListView),
                'details' => find.byType(InitiativeDetailsView),
                _ => find.byType(InitiativeFormView),
              };
              expect(page, findsOneWidget);
              expect(
                Directionality.of(tester.element(page)),
                lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
              );
            },
          );
        }
      }
    }

    testWidgets('Arabic labels and plurals render on the list', (tester) async {
      setUpApp(role: UserRole.admin, lang: 'ar');
      useTestInitiatives();
      await pumpAppAt(tester, desktopSize, Routes.initiatives);
      expect(find.text('مبادرة جديدة'), findsOneWidget);
      expect(find.text('14 مبادرة'), findsOneWidget);
      expect(find.text('المجال'), findsWidgets);
    });
  });
}
