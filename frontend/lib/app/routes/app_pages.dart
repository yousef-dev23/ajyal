import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/models/user_role.dart';
import '../../features/auth/bindings/auth_binding.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/register_view.dart';
import '../../features/auth/views/splash_view.dart';
import '../../features/initiatives/bindings/initiatives_bindings.dart';
import '../../features/initiatives/views/initiative_details_view.dart';
import '../../features/initiatives/views/initiative_form_view.dart';
import '../../features/initiatives/views/initiatives_list_view.dart';
import '../../features/settings/views/settings_view.dart';
import '../../shared/widgets/module_pending_view.dart';
import '../../shared/widgets/not_found_view.dart';
import '../middlewares/auth_middleware.dart';
import '../middlewares/guest_middleware.dart';
import '../middlewares/role_middleware.dart';
import 'app_routes.dart';

/// Route table: page + binding (DI) + middlewares (auth & role guards).
///
/// Modules whose screens belong to a later phase use [ModulePendingView];
/// their routes and role guards are final, so only `page`/`binding` change
/// when each screen is built.
abstract final class AppPages {
  static const _staff = UserRole.staff;
  static const _admin = [UserRole.admin];
  static const _volunteer = [UserRole.volunteer];

  static List<GetMiddleware> _guard([List<UserRole>? roles]) => [
    AuthMiddleware(),
    if (roles != null) RoleMiddleware(roles),
  ];

  static GetPage<dynamic> _pending(
    String name, {
    required String titleKey,
    required IconData icon,
    required String phaseKey,
    List<UserRole>? roles,
  }) => GetPage(
    name: name,
    page: () =>
        ModulePendingView(titleKey: titleKey, icon: icon, phaseKey: phaseKey),
    middlewares: _guard(roles),
  );

  static final unknownRoute = GetPage<dynamic>(
    name: '/not-found',
    page: () => const NotFoundView(),
  );

  static final pages = <GetPage<dynamic>>[
    // ── Public ───────────────────────────────────────────────────────────
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      middlewares: [GuestMiddleware()],
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
      middlewares: [GuestMiddleware()],
    ),

    // ── Dashboard ────────────────────────────────────────────────────────
    _pending(
      Routes.dashboard,
      titleKey: 'dashboard',
      icon: Icons.space_dashboard_rounded,
      phaseKey: 'phase_week3',
    ),

    // ── Initiatives ──────────────────────────────────────────────────────
    GetPage(
      name: Routes.initiatives,
      page: () => const InitiativesListView(),
      binding: InitiativesListBinding(),
      middlewares: _guard(),
    ),
    GetPage(
      name: Routes.initiativeDetails,
      page: () => const InitiativeDetailsView(),
      binding: InitiativeDetailsBinding(),
      middlewares: _guard(),
    ),
    GetPage(
      name: Routes.initiativeForm,
      page: () => const InitiativeFormView(),
      binding: InitiativeFormBinding(),
      middlewares: _guard(_staff),
    ),

    // ── Volunteers ───────────────────────────────────────────────────────
    _pending(
      Routes.volunteers,
      titleKey: 'volunteers',
      icon: Icons.groups_rounded,
      phaseKey: 'phase_week2',
      roles: _staff,
    ),
    _pending(
      Routes.volunteerDetails,
      titleKey: 'volunteer_details',
      icon: Icons.badge_rounded,
      phaseKey: 'phase_week2',
      roles: _staff,
    ),
    _pending(
      Routes.volunteerForm,
      titleKey: 'volunteer_form',
      icon: Icons.person_add_alt_1_rounded,
      phaseKey: 'phase_week2',
      roles: _staff,
    ),
    _pending(
      Routes.volunteerImport,
      titleKey: 'volunteer_import',
      icon: Icons.upload_file_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),
    _pending(
      Routes.importJobs,
      titleKey: 'import_jobs',
      icon: Icons.fact_check_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),

    // ── Assignments ──────────────────────────────────────────────────────
    _pending(
      Routes.assignments,
      titleKey: 'assignments',
      icon: Icons.assignment_ind_rounded,
      phaseKey: 'phase_week2',
      roles: _staff,
    ),
    _pending(
      Routes.assignmentsBulk,
      titleKey: 'bulk_assign',
      icon: Icons.group_add_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),
    _pending(
      Routes.myAssignments,
      titleKey: 'my_assignments',
      icon: Icons.assignment_turned_in_rounded,
      phaseKey: 'phase_week2',
      roles: _volunteer,
    ),

    // ── Events ───────────────────────────────────────────────────────────
    _pending(
      Routes.events,
      titleKey: 'events',
      icon: Icons.event_rounded,
      phaseKey: 'phase_week2',
    ),
    _pending(
      Routes.eventDetails,
      titleKey: 'event_details',
      icon: Icons.map_rounded,
      phaseKey: 'phase_week2',
    ),
    _pending(
      Routes.eventForm,
      titleKey: 'event_form',
      icon: Icons.edit_calendar_rounded,
      phaseKey: 'phase_week2',
      roles: _staff,
    ),

    // ── Proposals ────────────────────────────────────────────────────────
    _pending(
      Routes.proposals,
      titleKey: 'proposals',
      icon: Icons.request_quote_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),
    _pending(
      Routes.proposalDetails,
      titleKey: 'proposal_details',
      icon: Icons.description_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),
    _pending(
      Routes.proposalForm,
      titleKey: 'proposal_form',
      icon: Icons.auto_awesome_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),

    // ── Partners & organizations ─────────────────────────────────────────
    _pending(
      Routes.partners,
      titleKey: 'partners',
      icon: Icons.handshake_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),
    _pending(
      Routes.organizations,
      titleKey: 'organizations',
      icon: Icons.apartment_rounded,
      phaseKey: 'phase_week3',
      roles: _staff,
    ),

    // ── Notifications ────────────────────────────────────────────────────
    _pending(
      Routes.notifications,
      titleKey: 'notifications',
      icon: Icons.notifications_rounded,
      phaseKey: 'phase_week3',
    ),

    // ── Administration ───────────────────────────────────────────────────
    _pending(
      Routes.users,
      titleKey: 'users',
      icon: Icons.manage_accounts_rounded,
      phaseKey: 'phase_week4',
      roles: _admin,
    ),
    _pending(
      Routes.activityLogs,
      titleKey: 'activity_logs',
      icon: Icons.history_rounded,
      phaseKey: 'phase_week4',
      roles: _admin,
    ),

    // ── Account ──────────────────────────────────────────────────────────
    _pending(
      Routes.profile,
      titleKey: 'profile',
      icon: Icons.person_rounded,
      phaseKey: 'phase_week4',
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsView(),
      middlewares: _guard(),
    ),
  ];
}
