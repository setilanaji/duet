import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/duet/duet_bloc.dart';
import '../theme/breakpoints.dart';
import '../theme/tokens.dart';
import 'duet_widgets.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  static const navItems = <_NavItem>[
    _NavItem('Home', '/app/dashboard', Icons.dashboard_rounded),
    _NavItem('Transactions', '/app/transactions', Icons.swap_horiz_rounded),
    _NavItem('Budgets', '/app/budgets', Icons.pie_chart_outline_rounded),
    _NavItem('Insights', '/app/insights', Icons.insights_rounded),
    _NavItem('Wallet', '/app/wallet', Icons.account_balance_wallet_rounded),
    _NavItem('Profile', '/app/profile', Icons.person_rounded),
    _NavItem('Customize', '/app/customize', Icons.palette_rounded),
    _NavItem('Settings', '/app/settings', Icons.settings_rounded),
  ];

  static const _fabRoutes = {
    '/app/dashboard',
    '/app/transactions',
    '/app/budgets',
    '/app/wallet',
  };

  @override
  Widget build(BuildContext context) {
    final routerState = GoRouterState.of(context);
    final location = routerState.uri.toString();
    final pathOnly = routerState.uri.path;
    final isWide = Breakpoints.isExpanded(Breakpoints.viewport(context));
    final showFab = !isWide && _fabRoutes.contains(pathOnly);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: isWide ? _WideLayout(location: location, child: child) : child,
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/app/transactions/add'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add'),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: isWide ? null : _MobileBottomNav(location: location),
    );
  }
}

class _NavItem {
  final String label;
  final String path;
  final IconData icon;
  const _NavItem(this.label, this.path, this.icon);
}

class _WideLayout extends StatelessWidget {
  final Widget child;
  final String location;
  const _WideLayout({required this.child, required this.location});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 268, child: _Sidebar(location: location)),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(36, 28, 36, 56),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: Breakpoints.contentMax),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Sidebar extends StatelessWidget {
  final String location;
  const _Sidebar({required this.location});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final state = context.watch<DuetBloc>().state.state;
    final insight = state?.insights.isNotEmpty == true ? state!.insights.first.message : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'duet',
            style: TextStyle(
              color: primary,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 28),
          for (final item in AppShell.navItems)
            _SidebarLink(item: item, active: _isActive(location, item.path)),
          const Spacer(),
          DuetMascotCard(
            mascotAsset: 'insight',
            greeting: 'Gentle check-in',
            message: insight ?? 'Duet is ready for your next money habit.',
            accent: Icon(Icons.auto_awesome_rounded, color: primary, size: 16),
          ),
        ],
      ),
    );
  }

  bool _isActive(String location, String path) {
    if (path == '/app/dashboard' && (location == '/app' || location == '/app/')) return true;
    if (location == path) return true;
    // Treat sub-routes as belonging to their parent (e.g. /app/transactions/add).
    return location.startsWith('$path/');
  }
}

class _SidebarLink extends StatelessWidget {
  final _NavItem item;
  final bool active;
  const _SidebarLink({required this.item, required this.active});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.go(item.path),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(item.icon, size: 20, color: active ? primary : DuetTokens.cSubtle),
            const SizedBox(width: 12),
            Text(
              item.label,
              style: TextStyle(
                color: active ? primary : DuetTokens.cInk,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileBottomNav extends StatelessWidget {
  final String location;
  const _MobileBottomNav({required this.location});

  static const _items = <_NavItem>[
    _NavItem('Home', '/app/dashboard', Icons.home_rounded),
    _NavItem('Transactions', '/app/transactions', Icons.swap_horiz_rounded),
    _NavItem('Budgets', '/app/budgets', Icons.pie_chart_outline_rounded),
    _NavItem('Wallet', '/app/wallet', Icons.account_balance_wallet_rounded),
    _NavItem('Profile', '/app/profile', Icons.person_rounded),
  ];

  bool _isActive(String path) {
    if (location == path) return true;
    return location.startsWith('$path/');
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: DuetTokens.cardShadow,
        ),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final item in _items)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => context.go(item.path),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(item.icon, size: 22, color: _isActive(item.path) ? primary : DuetTokens.cSubtle),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: _isActive(item.path) ? primary : DuetTokens.cSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DuetBloc>().state.state;
    final initials = state?.data.profile.avatarInitials ?? 'DU';
    return LayoutBuilder(
      builder: (context, constraints) {
        // Stack into rows only when there's room for title + actions + avatar.
        final horizontal = constraints.maxWidth >= Breakpoints.compactMax;
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Flex(
            direction: horizontal ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment:
                horizontal ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: horizontal ? 1 : 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MiniLabel(eyebrow),
                    const SizedBox(height: 8),
                    Text(title, style: Theme.of(context).textTheme.headlineLarge),
                    if (subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              if (horizontal) ...[
                ...actions.map((w) =>
                    Padding(padding: const EdgeInsets.only(left: 12), child: w)),
                const SizedBox(width: 12),
                CircleAvatarBadge(initials: initials),
              ] else ...[
                const SizedBox(height: 16),
                Wrap(spacing: 12, runSpacing: 12, children: actions),
              ]
            ],
          ),
        );
      },
    );
  }
}
