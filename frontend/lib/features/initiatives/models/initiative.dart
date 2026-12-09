import 'package:flutter/material.dart';

import '../../../core/extensions/date_ext.dart';

/// Initiative lifecycle (backend enum `InitiativeStatus`).
enum InitiativeStatus {
  draft('DRAFT'),
  active('ACTIVE'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  const InitiativeStatus(this.apiValue);
  final String apiValue;

  /// Shared status labels: `status_draft`, `status_active`, ...
  String get labelKey => 'status_$name';

  static InitiativeStatus? tryParse(Object? value) {
    final v = value?.toString().toUpperCase();
    for (final s in values) {
      if (s.apiValue == v) return s;
    }
    return null;
  }
}

/// Field of work (backend enum `Category`).
enum InitiativeCategory {
  food('FOOD', Icons.restaurant_rounded),
  health('HEALTH', Icons.health_and_safety_rounded),
  education('EDUCATION', Icons.school_rounded),
  shelter('SHELTER', Icons.night_shelter_rounded),
  water('WATER', Icons.water_drop_rounded),
  psychosocial('PSYCHOSOCIAL', Icons.diversity_1_rounded),
  other('OTHER', Icons.category_rounded);

  const InitiativeCategory(this.apiValue, this.icon);
  final String apiValue;
  final IconData icon;

  String get labelKey => 'category_$name';

  static InitiativeCategory? tryParse(Object? value) {
    final v = value?.toString().toUpperCase();
    for (final c in values) {
      if (c.apiValue == v) return c;
    }
    return null;
  }
}

/// Minimal organization reference used by initiatives (id + display name).
class OrganizationRef {
  const OrganizationRef({required this.id, required this.name});

  final String id;
  final String name;

  factory OrganizationRef.fromJson(Map<String, dynamic> json) =>
      OrganizationRef(id: '${json['id'] ?? ''}', name: '${json['name'] ?? ''}');

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) => other is OrganizationRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A community initiative.
///
/// Field names follow the team's agreed data model. The JSON shape of the
/// real API (nesting of the organization, counts, nullability) is still to
/// be confirmed: see `docs/initiatives-backend-contract-questions.md`.
class Initiative {
  const Initiative({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.startDate,
    required this.locationName,
    required this.targetBeneficiaries,
    required this.budget,
    required this.organizationId,
    this.endDate,
    this.latitude,
    this.longitude,
    this.organization,
    this.coordinatorId,
    this.coordinatorName,
    this.eventsCount,
    this.assignmentsCount,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final InitiativeCategory category;
  final InitiativeStatus status;
  final DateTime startDate;
  final DateTime? endDate;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final int targetBeneficiaries;
  final double budget;
  final String organizationId;

  /// Present when the backend includes the organization (details, maybe list).
  final OrganizationRef? organization;
  final String? coordinatorId;
  final String? coordinatorName;

  /// Participation figures; null when the response does not include them.
  final int? eventsCount;
  final int? assignmentsCount;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Inclusive length in days, when an end date is known.
  int? get durationDays {
    final end = endDate;
    if (end == null) return null;
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    final e = DateTime(end.year, end.month, end.day);
    return e.difference(s).inDays + 1;
  }

  /// Values for the edit form.
  InitiativeInput toInput() => InitiativeInput(
    title: title,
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

  /// Tolerant parser: unknown enum values fall back to safe defaults and
  /// numbers may arrive as int, double or string.
  factory Initiative.fromJson(Map<String, dynamic> json) {
    final org = json['organization'];
    final coordinator = json['coordinator'];
    return Initiative(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      description: '${json['description'] ?? ''}',
      category:
          InitiativeCategory.tryParse(json['category']) ??
          InitiativeCategory.other,
      status:
          InitiativeStatus.tryParse(json['status']) ?? InitiativeStatus.draft,
      startDate: parseApiDate(json['startDate']) ?? DateTime(1970),
      endDate: parseApiDate(json['endDate']),
      locationName: '${json['locationName'] ?? ''}',
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      targetBeneficiaries: _toInt(json['targetBeneficiaries']) ?? 0,
      budget: _toDouble(json['budget']) ?? 0,
      organizationId:
          '${json['organizationId'] ?? (org is Map ? org['id'] : null) ?? ''}',
      organization: org is Map
          ? OrganizationRef.fromJson(Map<String, dynamic>.from(org))
          : null,
      coordinatorId: json['coordinatorId']?.toString(),
      coordinatorName: coordinator is Map
          ? coordinator['name']?.toString()
          : null,
      eventsCount: _toInt(json['eventsCount']),
      assignmentsCount: _toInt(json['assignmentsCount']),
      createdAt: parseApiDate(json['createdAt']),
      updatedAt: parseApiDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.apiValue,
    'status': status.apiValue,
    'startDate': startDate.toUtc().toIso8601String(),
    'endDate': endDate?.toUtc().toIso8601String(),
    'locationName': locationName,
    'latitude': latitude,
    'longitude': longitude,
    'targetBeneficiaries': targetBeneficiaries,
    'budget': budget,
    'organizationId': organizationId,
    if (organization != null) 'organization': organization!.toJson(),
    'coordinatorId': coordinatorId,
    'eventsCount': eventsCount,
    'assignmentsCount': assignmentsCount,
    'createdAt': createdAt?.toUtc().toIso8601String(),
    'updatedAt': updatedAt?.toUtc().toIso8601String(),
  };

  Initiative copyWith({
    InitiativeInput? input,
    OrganizationRef? organization,
    DateTime? updatedAt,
  }) {
    final i = input;
    return Initiative(
      id: id,
      title: i?.title ?? title,
      description: i?.description ?? description,
      category: i?.category ?? category,
      status: i?.status ?? status,
      startDate: i?.startDate ?? startDate,
      endDate: i != null ? i.endDate : endDate,
      locationName: i?.locationName ?? locationName,
      latitude: i != null ? i.latitude : latitude,
      longitude: i != null ? i.longitude : longitude,
      targetBeneficiaries: i?.targetBeneficiaries ?? targetBeneficiaries,
      budget: i?.budget ?? budget,
      organizationId: i?.organizationId ?? organizationId,
      organization: organization ?? this.organization,
      coordinatorId: coordinatorId,
      coordinatorName: coordinatorName,
      eventsCount: eventsCount,
      assignmentsCount: assignmentsCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double? _toDouble(Object? v) =>
      v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

  static int? _toInt(Object? v) =>
      v is num ? v.toInt() : int.tryParse('${v ?? ''}');
}

/// Values the user edits when creating or updating an initiative.
///
/// [latitude]/[longitude] have no form field yet (the map picker comes with
/// the maps work); on edit they are carried over unchanged.
class InitiativeInput {
  const InitiativeInput({
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.startDate,
    required this.locationName,
    required this.targetBeneficiaries,
    required this.budget,
    required this.organizationId,
    this.endDate,
    this.latitude,
    this.longitude,
  });

  final String title;
  final String description;
  final InitiativeCategory category;
  final InitiativeStatus status;
  final DateTime startDate;
  final DateTime? endDate;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final int targetBeneficiaries;
  final double budget;
  final String organizationId;

  /// Candidate request body. Field names mirror the data model; the exact
  /// create/update payload must be confirmed with the backend team.
  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'category': category.apiValue,
    'status': status.apiValue,
    'startDate': startDate.toApi(),
    'endDate': endDate?.toApi(),
    'locationName': locationName,
    'latitude': latitude,
    'longitude': longitude,
    'targetBeneficiaries': targetBeneficiaries,
    'budget': budget,
    'organizationId': organizationId,
  };

  @override
  bool operator ==(Object other) =>
      other is InitiativeInput &&
      other.title == title &&
      other.description == description &&
      other.category == category &&
      other.status == status &&
      other.startDate == startDate &&
      other.endDate == endDate &&
      other.locationName == locationName &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.targetBeneficiaries == targetBeneficiaries &&
      other.budget == budget &&
      other.organizationId == organizationId;

  @override
  int get hashCode => Object.hash(
    title,
    description,
    category,
    status,
    startDate,
    endDate,
    locationName,
    latitude,
    longitude,
    targetBeneficiaries,
    budget,
    organizationId,
  );
}
