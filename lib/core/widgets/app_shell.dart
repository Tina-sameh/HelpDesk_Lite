import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_constants.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'navigation_item.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.navigationItems,
    this.userName,
    this.onLogout,
  });

  final Widget child;
  final List<NavigationItem> navigationItems;
  final String? userName;
  final VoidCallback? onLogout;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    for (var i = 0; i < widget.navigationItems.length; i++) {
      if (location.startsWith(widget.navigationItems[i].path)) {
        return i;
      }
    }
    return 0;
  }

  String _pageTitle(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    for (final item in widget.navigationItems) {
      if (location.startsWith(item.path)) {
        return item.label;
      }
    }
    return AppConstants.appName;
  }

  void _onDestinationSelected(int index) {
    final item = widget.navigationItems[index];
    context.go(item.path);
    if (Responsive.isMobile(context)) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final selectedIndex = _selectedIndex(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: isDesktop ? null : _buildDrawer(context, selectedIndex),
      body: Row(
        children: [
          if (isDesktop) _buildNavigationRail(context, selectedIndex),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationRail(BuildContext context, int selectedIndex) {
    return NavigationRail(
      extended: true,
      minExtendedWidth: 232,
      backgroundColor: AppTheme.ink,
      selectedIndex: selectedIndex,
      onDestinationSelected: _onDestinationSelected,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.signalBlue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.support_agent, color: AppTheme.signalBlue, size: 22),
            ),
            const SizedBox(width: 12),
            Text(
              'HelpDesk',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
            ),
          ],
        ),
      ),
      destinations: widget.navigationItems
          .map(
            (item) => NavigationRailDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon ?? item.icon),
              label: Text(item.label),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDrawer(BuildContext context, int selectedIndex) {
    return Drawer(
      child: Theme(
        data: Theme.of(context).copyWith(
          iconTheme: const IconThemeData(color: Colors.white70),
          listTileTheme: const ListTileThemeData(
            textColor: Colors.white,
            iconColor: Colors.white70,
            selectedColor: Colors.white,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
              color: AppTheme.inkSurface,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.signalBlue.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.support_agent, color: AppTheme.signalBlue),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: widget.navigationItems.length,
                itemBuilder: (context, index) {
                  final item = widget.navigationItems[index];
                  final isSelected = index == selectedIndex;

                  return ListTile(
                    leading: Icon(
                      isSelected ? (item.selectedIcon ?? item.icon) : item.icon,
                      color: isSelected ? AppTheme.signalBlue : Colors.white70,
                    ),
                    title: Text(
                      item.label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    selectedTileColor: AppTheme.signalBlue.withValues(alpha: 0.12),
                    onTap: () => _onDestinationSelected(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: const Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (!Responsive.isDesktop(context))
                  IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                Text(
                  _pageTitle(context),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                if (widget.userName != null) ...[
                  _buildUserAvatar(widget.userName!),
                  const SizedBox(width: 10),
                  Text(
                    widget.userName!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(width: 4),
                ],
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'logout') {
                      widget.onLogout?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'logout',
                      child: ListTile(
                        leading: Icon(Icons.logout),
                        title: Text('Logout'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserAvatar(String userName) {
    final initials = userName.trim().isEmpty
        ? '?'
        : userName
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((part) => part.isNotEmpty ? part[0].toUpperCase() : '')
            .join();

    return CircleAvatar(
      radius: 16,
      backgroundColor: AppTheme.signalBlue.withValues(alpha: 0.12),
      child: Text(
        initials,
        style: const TextStyle(
          color: AppTheme.signalBlue,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
