import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/navigation/app_menu.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/extensions/context_ext.dart';
import '../../features/auth/controllers/auth_controller.dart';
import 'brand_mark.dart';
import 'shell_actions.dart';
import 'user_avatar.dart';

/// The signed-in application shell, used by every protected page.
///
/// - phone (< 600): app bar + drawer + bottom navigation bar;
/// - tablet (600–1024): navigation rail;
/// - desktop (> 1024): full sidebar with sections.
///
/// The menu is built from [AppMenu] for the signed-in user's role.
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final route = ModalRoute.of(context)?.settings.name ?? Get.currentRoute;

    return Obx(() {
      final items = AppMenu.forRole(auth.role);
      final current = AppMenu.matchRoute(route, items);
      final isTopLevel = current != null && current.route == route;

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          if (width < Breakpoints.mobile) {
            return _buildMobile(context, items, current, isTopLevel);
          }
          final isDesktop = width >= Breakpoints.desktop;
          return Scaffold(
            body: Row(
              children: [
                if (isDesktop)
                  SizedBox(
                    width: 272,
                    child: _NavigationPanel(items: items, current: current),
                  )
                else
                  _Rail(items: items, current: current),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Scaffold(
                    appBar: _appBar(context, current, isTopLevel),
                    body: body,
                    floatingActionButton: floatingActionButton,
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildMobile(
    BuildContext context,
    List<MenuItem> items,
    MenuItem? current,
    bool isTopLevel,
  ) {
    final primary = AppMenu.mobilePrimaryFor(Get.find<AuthController>().role);
    final primaryIndex = current == null
        ? -1
        : primary.indexWhere((i) => i.route == current.route);

    return Scaffold(
      appBar: _appBar(context, current, isTopLevel, compact: true),
      drawer: isTopLevel
          ? Drawer(
              child: _NavigationPanel(items: items, current: current),
            )
          : null,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: isTopLevel && primary.isNotEmpty
          ? Builder(
              builder: (context) => NavigationBar(
                selectedIndex: primaryIndex >= 0
                    ? primaryIndex
                    : primary.length,
                onDestinationSelected: (i) {
                  if (i == primary.length) {
                    Scaffold.of(context).openDrawer();
                  } else {
                    _go(primary[i].route);
                  }
                },
                destinations: [
                  for (final item in primary)
                    NavigationDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: item.labelKey.tr,
                    ),
                  NavigationDestination(
                    icon: const Icon(Icons.menu_rounded),
                    label: 'more'.tr,
                  ),
                ],
              ),
            )
          : null,
    );
  }

  PreferredSizeWidget _appBar(
    BuildContext context,
    MenuItem? current,
    bool isTopLevel, {
    bool compact = false,
  }) {
    final canPop = Navigator.of(context).canPop();
    Widget? leading;
    // A sub-page opened directly (web refresh / deep link) has nothing to
    // pop back to: offer a way up to its module instead.
    if (!isTopLevel && !canPop && current != null) {
      leading = IconButton(
        tooltip: 'back'.tr,
        icon: const BackButtonIcon(),
        onPressed: () => _go(current.route),
      );
    }

    return AppBar(
      leading: leading,
      automaticallyImplyLeading: leading == null,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        ...actions,
        LanguageToggleButton(compact: compact),
        const ThemeToggleButton(),
        const NotificationsButton(),
        const AccountMenuButton(),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }

  static void _go(String route) {
    if (Get.currentRoute == route) return;
    Get.offAllNamed(route);
  }
}

/// Sidebar content, shared by the desktop sidebar and the phone drawer.
class _NavigationPanel extends StatelessWidget {
  const _NavigationPanel({required this.items, required this.current});

  final List<MenuItem> items;
  final MenuItem? current;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final sections = <MenuSection, List<MenuItem>>{};
    for (final item in items) {
      sections.putIfAbsent(item.section, () => []).add(item);
    }

    return Material(
      color: context.colors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: BrandMark(size: 40),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                children: [
                  for (final entry in sections.entries) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        16,
                        12,
                        6,
                      ),
                      child: Text(
                        AppMenu.sectionLabelKey(entry.key).tr,
                        style: context.texts.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          letterSpacing: context.isRtl ? 0 : 0.6,
                        ),
                      ),
                    ),
                    for (final item in entry.value)
                      _NavTile(item: item, selected: item == current),
                  ],
                ],
              ),
            ),
            const Divider(),
            Obx(() {
              final user = auth.user.value;
              if (user == null) return const SizedBox.shrink();
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: UserAvatar(name: user.name, imageUrl: user.avatarUrl),
                title: Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(user.role.labelKey.tr),
                trailing: IconButton(
                  tooltip: 'sign_out'.tr,
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: auth.logout,
                ),
              );
            }),
            AppSpacing.gapXs,
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.selected});

  final MenuItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        selected: selected,
        dense: true,
        minLeadingWidth: 24,
        visualDensity: const VisualDensity(vertical: -1),
        selectedColor: scheme.onPrimaryContainer,
        selectedTileColor: scheme.primaryContainer,
        leading: Icon(selected ? item.selectedIcon : item.icon, size: 22),
        title: Text(
          item.labelKey.tr,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        onTap: () {
          final scaffold = Scaffold.maybeOf(context);
          if (scaffold?.isDrawerOpen ?? false) scaffold!.closeDrawer();
          ResponsiveScaffold._go(item.route);
        },
      ),
    );
  }
}

/// Tablet navigation rail.
class _Rail extends StatelessWidget {
  const _Rail({required this.items, required this.current});

  final List<MenuItem> items;
  final MenuItem? current;

  @override
  Widget build(BuildContext context) {
    final index = current == null ? null : items.indexOf(current!);
    return NavigationRail(
      minWidth: 88,
      // Scrolls when the role has more modules than fit vertically.
      scrollable: true,
      selectedIndex: (index == null || index < 0) ? null : index,
      onDestinationSelected: (i) => ResponsiveScaffold._go(items[i].route),
      leading: const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: BrandMark(size: 40, showName: false),
      ),
      destinations: [
        for (final item in items)
          NavigationRailDestination(
            icon: Tooltip(message: item.labelKey.tr, child: Icon(item.icon)),
            selectedIcon: Icon(item.selectedIcon),
            label: SizedBox(
              width: 76,
              child: Text(
                item.labelKey.tr,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}
