import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final IconData iconSelected;
  final String route;
  const _NavItem(this.label, this.icon, this.iconSelected, this.route);
}

const _items = <_NavItem>[
  _NavItem('Dashboard', Icons.space_dashboard_outlined,
      Icons.space_dashboard_rounded, '/dashboard'),
  _NavItem('Foydalanuvchilar', Icons.people_outline_rounded,
      Icons.people_rounded, '/users'),
  _NavItem('Guruhlar', Icons.school_outlined, Icons.school_rounded, '/groups'),
  _NavItem('Vazifalar', Icons.assignment_outlined,
      Icons.assignment_rounded, '/tasks'),
  _NavItem('Yana', Icons.menu_rounded, Icons.menu_rounded, '/_more'),
];

class ShellScaffold extends StatelessWidget {
  final Widget child;
  const ShellScaffold({super.key, required this.child});

  int _selectedIndex(String location) {
    for (var i = 0; i < _items.length - 1; i++) {
      if (location.startsWith(_items[i].route)) return i;
    }
    if (location.startsWith('/submitted') ||
        location.startsWith('/leaderboard') ||
        location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  void _onTap(BuildContext context, int idx) {
    if (idx == 4) {
      _showMoreSheet(context);
      return;
    }
    context.go(_items[idx].route);
  }

  void _showMoreSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              _moreTile(ctx, Icons.fact_check_outlined,
                  'Topshirilgan vazifalar', '/submitted'),
              _moreTile(ctx, Icons.emoji_events_outlined, 'Reyting',
                  '/leaderboard'),
              _moreTile(
                  ctx, Icons.settings_outlined, 'Sozlamalar', '/settings'),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moreTile(BuildContext ctx, IconData icon, String label, String route) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Theme.of(ctx).colorScheme.primary, size: 20),
      ),
      title: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () {
        Navigator.pop(ctx);
        ctx.go(route);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selected = _selectedIndex(location);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (idx) => _onTap(context, idx),
        destinations: [
          for (var i = 0; i < _items.length; i++)
            NavigationDestination(
              icon: Icon(_items[i].icon),
              selectedIcon: Icon(_items[i].iconSelected),
              label: _items[i].label,
            ),
        ],
      ),
    );
  }
}
