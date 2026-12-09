import 'dart:async';

import 'package:ajyal/app/ajyal_app.dart';
import 'package:ajyal/app/bindings/initial_binding.dart';
import 'package:ajyal/core/api/api_exception.dart';
import 'package:ajyal/core/api/paginated.dart';
import 'package:ajyal/core/controllers/list_query.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:ajyal/core/storage/session_storage.dart';
import 'package:ajyal/features/auth/controllers/auth_controller.dart';
import 'package:ajyal/features/auth/models/user.dart';
import 'package:ajyal/features/initiatives/data/initiatives_repository.dart';
import 'package:ajyal/features/initiatives/data/mock_initiatives_repository.dart';
import 'package:ajyal/features/initiatives/models/initiative.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

const phoneSize = Size(360, 740);
const tabletSize = Size(800, 1000);
const desktopSize = Size(1440, 900);

/// Registers the real app services over in-memory storage.
///
/// [role] given → a signed-in user with a token;
/// [tokenOnly] → a stored token whose user has not been restored yet.
AuthController setUpApp({
  UserRole? role,
  bool tokenOnly = false,
  String lang = 'en',
  String userId = 'u1',
}) {
  Get.reset();
  Get.testMode = true;
  final store = MemoryStore()..write('lang', lang);
  if (role != null || tokenOnly) store.write('token', 'test-token');
  InitialBinding(store: store).dependencies();

  final auth = Get.find<AuthController>();
  if (role != null) {
    auth.user.value = User(
      id: userId,
      name: 'Test ${role.name}',
      email: '${role.name}@ajyal.ps',
      role: role,
    );
  }
  return auth;
}

/// Pumps the real app at [size], starting on [route].
Future<void> pumpAppAt(WidgetTester tester, Size size, String route) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(AjyalApp(initialRoute: route));
  await tester.pumpAndSettle();
}

/// Lets GetX snackbars finish (they run on timers) so no timer is left
/// pending when a test ends.
Future<void> settleSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

/// An [InitiativesRepository] over the mock (no latency) that tests can
/// slow down, break, and count calls on.
class TestInitiativesRepository implements InitiativesRepository {
  TestInitiativesRepository({List<Initiative>? seed})
    : inner = MockInitiativesRepository(
        currentUser: () => Get.find<AuthController>().user.value,
        seed: seed,
        latency: Duration.zero,
        clock: () => DateTime(2026, 12, 8, 10),
      );

  final MockInitiativesRepository inner;

  /// When set, every call waits for it to complete.
  Completer<void>? gate;

  /// When set, `list` throws this.
  ApiException? listError;

  final queries = <ListQuery>[];
  int createCalls = 0;
  int updateCalls = 0;

  Future<void> _wait() async {
    if (gate != null) await gate!.future;
  }

  @override
  Future<Paginated<Initiative>> list(ListQuery query) async {
    queries.add(query);
    await _wait();
    if (listError != null) throw listError!;
    return inner.list(query);
  }

  @override
  Future<Initiative> getById(String id) async {
    await _wait();
    return inner.getById(id);
  }

  @override
  Future<Initiative> create(InitiativeInput input) async {
    createCalls++;
    await _wait();
    return inner.create(input);
  }

  @override
  Future<Initiative> update(String id, InitiativeInput input) async {
    updateCalls++;
    await _wait();
    return inner.update(id, input);
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    return inner.delete(id);
  }

  @override
  Future<List<OrganizationRef>> organizations() async {
    await _wait();
    return inner.organizations();
  }
}

/// Registers [repo] (or a fresh one) as the app's initiatives repository.
/// Call after [setUpApp].
TestInitiativesRepository useTestInitiatives([
  TestInitiativesRepository? repo,
]) {
  final r = repo ?? TestInitiativesRepository();
  Get.put<InitiativesRepository>(r, permanent: true);
  return r;
}
