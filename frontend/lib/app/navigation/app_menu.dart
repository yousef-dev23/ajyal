import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../routes/app_routes.dart';

enum MenuSection { main, operations, planning, administration, account }

/// One entry of the navigation menu.
class MenuItem {
  const MenuItem({
    required this.route,
    required this.labelKey,
    required this.icon,
    required this.selectedIcon,
    required this.roles,
    required this.section,
  });

  final String route;
  final String labelKey;
  final IconData icon;
  final IconData selectedIcon;
  final List<UserRole> roles;
  final MenuSection section;
}

/// The 10 modules and who sees them in navigation.
abstract final class AppMenu {
  static const _all = UserRole.all;
  static const _staff = UserRole.staff;
  static const _admin = [UserRole.admin];
  static const _volunteer = [UserRole.volunteer];

  static const items = <MenuItem>[
    MenuItem(
      route: Routes.dashboard,
      labelKey: 'dashboard',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard_rounded,
      roles: _all,
      section: MenuSection.main,
    ),
    MenuItem(
      route: Routes.initiatives,
      labelKey: 'initiatives',
      icon: Icons.volunteer_activism_outlined,
      selectedIcon: Icons.volunteer_activism_rounded,
      roles: _all,
      section: MenuSection.operations,
    ),
    MenuItem(
      route: Routes.volunteers,
      labelKey: 'volunteers',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
      roles: _staff,
      section: MenuSection.operations,
    ),
    MenuItem(
      route: Routes.assignments,
      labelKey: 'assignments',
      icon: Icons.assignment_ind_outlined,
      selectedIcon: Icons.assignment_ind_rounded,
      roles: _staff,
      section: MenuSection.operations,
    ),
    MenuItem(
      route: Routes.myAssignments,
      labelKey: 'my_assignments',
      icon: Icons.assignment_turned_in_outlined,
      selectedIcon: Icons.assignment_turned_in_rounded,
      roles: _volunteer,
      section: MenuSection.operations,
    ),
    MenuItem(
      route: Routes.events,
      labelKey: 'events',
      icon: Icons.event_outlined,
      selectedIcon: Icons.event_rounded,
      roles: _all,
      section: MenuSection.operations,
    ),
    MenuItem(
      route: Routes.proposals,
      labelKey: 'proposals',
      icon: Icons.request_quote_outlined,
      selectedIcon: Icons.request_quote_rounded,
      roles: _staff,
      section: MenuSection.planning,
    ),
    MenuItem(
      route: Routes.partners,
      labelKey: 'partners',
      icon: Icons.handshake_outlined,
      selectedIcon: Icons.handshake_rounded,
      roles: _staff,
      section: MenuSection.planning,
    ),
    MenuItem(
      route: Routes.organizations,
      labelKey: 'organizations',
      icon: Icons.apartment_outlined,
      selectedIcon: Icons.apartment_rounded,
      roles: _staff,
      section: MenuSection.planning,
    ),
    MenuItem(
      route: Routes.users,
      labelKey: 'users',
      icon: Icons.manage_accounts_outlined,
      selectedIcon: Icons.manage_accounts_rounded,
      roles: _admin,
      section: MenuSection.administration,
    ),
    MenuItem(
      route: Routes.activityLogs,
      labelKey: 'activity_logs',
      icon: Icons.history_outlined,
      selectedIcon: Icons.history_rounded,
      roles: _admin,
      section: MenuSection.administration,
    ),
    MenuItem(
      route: Routes.notifications,
      labelKey: 'notifications',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications_rounded,
      roles: _all,
      section: MenuSection.account,
    ),
    MenuItem(
      route: Routes.profile,
      labelKey: 'profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      roles: _all,
      section: MenuSection.account,
    ),
    MenuItem(
      route: Routes.settings,
      labelKey: 'settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      roles: _all,
      section: MenuSection.account,
    ),
  ];

  /// Shown in the phone bottom bar (the rest live in the drawer).
  static const _mobilePrimary = {
    UserRole.admin: [
      Routes.dashboard,
      Routes.initiatives,
      Routes.volunteers,
      Routes.events,
    ],
    UserRole.coordinator: [
      Routes.dashboard,
      Routes.initiatives,
      Routes.volunteers,
      Routes.events,
    ],
    UserRole.volunteer: [
      Routes.dashboard,
      Routes.initiatives,
      Routes.myAssignments,
      Routes.events,
    ],
  };

  static List<MenuItem> forRole(UserRole? role) => role == null
      ? const []
      : items.where((i) => i.roles.contains(role)).toList();

  static List<MenuItem> mobilePrimaryFor(UserRole? role) {
    if (role == null) return const [];
    final routes = _mobilePrimary[role]!;
    return [for (final r in routes) items.firstWhere((i) => i.route == r)];
  }

  /// The menu item a route belongs to (longest matching prefix), so that
  /// `/initiatives/details` highlights "Initiatives".
  static MenuItem? matchRoute(String route, List<MenuItem> candidates) {
    final path = route.split('?').first;
    MenuItem? best;
    for (final item in candidates) {
      final matches = path == item.route || path.startsWith('${item.route}/');
      if (matches && (best == null || item.route.length > best.route.length)) {
        best = item;
      }
    }
    return best;
  }

  static String sectionLabelKey(MenuSection s) => 'section_${s.name}';
}
