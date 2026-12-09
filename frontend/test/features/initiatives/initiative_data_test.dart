import 'package:ajyal/core/controllers/list_query.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:ajyal/features/auth/models/user.dart';
import 'package:ajyal/features/initiatives/data/initiatives_repository.dart';
import 'package:ajyal/features/initiatives/data/mock_initiatives_repository.dart';
import 'package:ajyal/features/initiatives/data/mock_initiatives_seed.dart';
import 'package:ajyal/features/initiatives/models/initiative.dart';
import 'package:ajyal/features/initiatives/models/initiative_permissions.dart';
import 'package:flutter_test/flutter_test.dart';

User _user(UserRole role, [String id = 'u1']) =>
    User(id: id, name: 'T', email: 't@t.ps', role: role);

InitiativeInput _input({
  String title = 'New initiative',
  String organizationId = 'org-1',
  double? lat,
}) => InitiativeInput(
  title: title,
  description: 'A description that is long enough.',
  category: InitiativeCategory.water,
  status: InitiativeStatus.draft,
  startDate: DateTime(2027, 1, 1),
  locationName: 'Gaza',
  targetBeneficiaries: 100,
  budget: 1000,
  organizationId: organizationId,
  latitude: lat,
);

void main() {
  group('Initiative model', () {
    test('parses the data-model fields and tolerates loose types', () {
      final i = Initiative.fromJson({
        'id': 'x1',
        'title': 'Water',
        'description': 'd',
        'category': 'water',
        'status': 'ACTIVE',
        'startDate': '2026-12-01T00:00:00.000Z',
        'endDate': null,
        'locationName': 'Rafah',
        'latitude': '31.29',
        'longitude': 34.25,
        'targetBeneficiaries': '120',
        'budget': 5000,
        'organizationId': 'org-1',
        'organization': {'id': 'org-1', 'name': 'Org'},
        'eventsCount': 3,
      });
      expect(i.category, InitiativeCategory.water);
      expect(i.status, InitiativeStatus.active);
      expect(i.latitude, 31.29);
      expect(i.targetBeneficiaries, 120);
      expect(i.budget, 5000.0);
      expect(i.endDate, isNull);
      expect(i.organization?.name, 'Org');
      expect(i.eventsCount, 3);
      expect(i.assignmentsCount, isNull);
    });

    test('unknown enum values fall back safely', () {
      final i = Initiative.fromJson({
        'id': 'x',
        'category': 'SPACE',
        'status': '??',
      });
      expect(i.category, InitiativeCategory.other);
      expect(i.status, InitiativeStatus.draft);
    });

    test('toJson → fromJson round trip keeps the values', () {
      final original = MockInitiativesSeed.initiatives().first;
      final copy = Initiative.fromJson(original.toJson());
      expect(copy.toInput(), original.toInput());
      expect(copy.organization, original.organization);
      expect(copy.assignmentsCount, original.assignmentsCount);
    });

    test('durationDays is inclusive and null without an end date', () {
      final i = MockInitiativesSeed.initiatives().first.copyWith(
        input: _input().copyWithDates(
          DateTime(2027, 1, 1),
          DateTime(2027, 1, 3),
        ),
      );
      expect(i.durationDays, 3);
      final open = i.copyWith(
        input: _input().copyWithDates(DateTime(2027, 1, 1), null),
      );
      expect(open.durationDays, isNull);
    });

    test('input JSON uses API enum values and ISO dates', () {
      final json = _input().toJson();
      expect(json['category'], 'WATER');
      expect(json['status'], 'DRAFT');
      expect(json['startDate'], endsWith('Z'));
    });
  });

  group('InitiativePermissions', () {
    final owned = MockInitiativesSeed.initiatives().first; // coord-1
    test('create: staff only', () {
      expect(InitiativePermissions.canCreate(_user(UserRole.admin)), isTrue);
      expect(
        InitiativePermissions.canCreate(_user(UserRole.coordinator)),
        isTrue,
      );
      expect(
        InitiativePermissions.canCreate(_user(UserRole.volunteer)),
        isFalse,
      );
      expect(InitiativePermissions.canCreate(null), isFalse);
    });

    test('edit: admin always, coordinator only their own', () {
      expect(InitiativePermissions.canEdit(_user(UserRole.admin), owned), true);
      expect(
        InitiativePermissions.canEdit(
          _user(UserRole.coordinator, 'coord-1'),
          owned,
        ),
        isTrue,
      );
      expect(
        InitiativePermissions.canEdit(
          _user(UserRole.coordinator, 'coord-2'),
          owned,
        ),
        isFalse,
      );
      expect(
        InitiativePermissions.canEdit(_user(UserRole.volunteer), owned),
        isFalse,
      );
    });

    test('delete: admin only', () {
      expect(InitiativePermissions.canDelete(_user(UserRole.admin)), isTrue);
      expect(
        InitiativePermissions.canDelete(_user(UserRole.coordinator)),
        isFalse,
      );
    });
  });

  group('MockInitiativesRepository', () {
    late User? current;
    late MockInitiativesRepository repo;

    setUp(() {
      current = _user(UserRole.admin);
      repo = MockInitiativesRepository(
        currentUser: () => current,
        latency: Duration.zero,
        clock: () => DateTime(2026, 12, 8),
      );
    });

    test('paginates with total and page count', () async {
      final all = MockInitiativesSeed.initiatives().length;
      final p1 = await repo.list(const ListQuery(limit: 5));
      expect(p1.items, hasLength(5));
      expect(p1.total, all);
      expect(p1.totalPages, (all / 5).ceil());
      final last = await repo.list(ListQuery(limit: 5, page: p1.totalPages));
      expect(last.items.length, all - 5 * (p1.totalPages - 1));
      final beyond = await repo.list(const ListQuery(limit: 5, page: 99));
      expect(beyond.items, isEmpty);
    });

    test('pages never overlap and cover every item exactly once', () async {
      final seen = <String>[];
      for (var page = 1; page <= 5; page++) {
        final p = await repo.list(
          ListQuery(page: page, limit: 3, sortBy: InitiativeSort.startDate),
        );
        seen.addAll(p.items.map((i) => i.id));
      }
      expect(seen.toSet(), hasLength(seen.length));
      expect(seen, hasLength(MockInitiativesSeed.initiatives().length));
    });

    test('searches title, description, location and organization', () async {
      expect(
        (await repo.list(const ListQuery(search: 'mawasi'))).items
            .map((i) => i.id),
        containsAll(['ini-01', 'ini-13']),
      );
      final arabic = await repo.list(const ListQuery(search: 'الأمل'));
      expect(arabic.items.every((i) => i.organizationId == 'org-2'), isTrue);
      expect(arabic.items, isNotEmpty);
    });

    test('filters by status, category and organization together', () async {
      final r = await repo.list(
        const ListQuery(
          limit: 50,
          filters: {
            InitiativeFilters.status: 'ACTIVE',
            InitiativeFilters.category: 'FOOD',
            InitiativeFilters.organizationId: 'org-2',
          },
        ),
      );
      expect(r.items, isNotEmpty);
      for (final i in r.items) {
        expect(i.status, InitiativeStatus.active);
        expect(i.category, InitiativeCategory.food);
        expect(i.organizationId, 'org-2');
      }
    });

    test('sorts by title ascending and descending', () async {
      final asc = await repo.list(
        const ListQuery(
          limit: 50,
          sortBy: InitiativeSort.title,
          order: SortOrder.asc,
        ),
      );
      final titles = asc.items.map((i) => i.title.toLowerCase()).toList();
      expect(titles, [...titles]..sort());
      final desc = await repo.list(
        const ListQuery(limit: 50, sortBy: InitiativeSort.title),
      );
      expect(desc.items.first.id, asc.items.last.id);
    });

    test('volunteers only see active initiatives', () async {
      current = _user(UserRole.volunteer);
      final r = await repo.list(const ListQuery(limit: 50));
      expect(r.items.every((i) => i.status == InitiativeStatus.active), true);
      await expectLater(
        repo.getById('ini-04'), // draft
        throwsA(isA<Exception>()),
      );
    });

    test(
      'create assigns an id, the creator as coordinator, timestamps',
      () async {
        current = _user(UserRole.coordinator, 'coord-9');
        final created = await repo.create(_input());
        expect(created.id, startsWith('mock-'));
        expect(created.coordinatorId, 'coord-9');
        expect(created.organization?.id, 'org-1');
        expect(created.createdAt, DateTime(2026, 12, 8));
        expect((await repo.getById(created.id)).title, 'New initiative');
      },
    );

    test('update changes fields and keeps what the input carries', () async {
      final before = await repo.getById('ini-01');
      final updated = await repo.update(
        'ini-01',
        before.toInput().copyWithTitle('Renamed'),
      );
      expect(updated.title, 'Renamed');
      expect(updated.latitude, before.latitude);
      expect(updated.createdAt, before.createdAt);
      expect(updated.updatedAt, DateTime(2026, 12, 8));
    });

    test('a coordinator cannot update someone else\'s initiative', () async {
      current = _user(UserRole.coordinator, 'coord-2');
      await expectLater(
        repo.update('ini-01', _input()), // owned by coord-1
        throwsA(isA<Exception>()),
      );
    });

    test('delete is admin-only and removes the item', () async {
      current = _user(UserRole.coordinator, 'coord-1');
      await expectLater(repo.delete('ini-01'), throwsA(isA<Exception>()));
      current = _user(UserRole.admin);
      await repo.delete('ini-01');
      await expectLater(repo.getById('ini-01'), throwsA(isA<Exception>()));
    });
  });
}

extension on InitiativeInput {
  InitiativeInput copyWithDates(DateTime start, DateTime? end) =>
      InitiativeInput(
        title: title,
        description: description,
        category: category,
        status: status,
        startDate: start,
        endDate: end,
        locationName: locationName,
        targetBeneficiaries: targetBeneficiaries,
        budget: budget,
        organizationId: organizationId,
      );

  InitiativeInput copyWithTitle(String newTitle) => InitiativeInput(
    title: newTitle,
    description: description,
    category: category,
    status: status,
    startDate: startDate,
    endDate: endDate,
    locationName: locationName,
    latitude: latitude,
    longitude: longitude,
    targetBeneficiaries: targetBeneficiaries,
    budget: budget,
    organizationId: organizationId,
  );
}
