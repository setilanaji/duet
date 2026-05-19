import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/auth/magic_link_screen.dart';
import '../screens/landing_screen.dart';
import '../screens/privacy_screen.dart';
import '../screens/terms_screen.dart';
import '../screens/data_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/wallet_setup_screen.dart';
import '../screens/app/dashboard_screen.dart';
import '../screens/app/transactions_screen.dart';
import '../screens/app/transaction_detail_screen.dart';
import '../screens/app/add_transaction_screen.dart';
import '../screens/app/budgets_screen.dart';
import '../screens/app/goals_screen.dart';
import '../screens/app/insights_screen.dart';
import '../screens/app/wallet_screen.dart';
import '../screens/app/profile_screen.dart';
import '../screens/app/customize_screen.dart';
import '../screens/app/settings_screen.dart';
import '../theme/tokens.dart';
import '../widgets/app_shell.dart';

/// Subtle fade transition for all routes. ~180ms feels alive without being slow.
CustomTransitionPage<T> _fadePage<T>(LocalKey key, Widget child) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    transitionsBuilder: (context, animation, _, c) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.012), end: Offset.zero).animate(curved),
          child: c,
        ),
      );
    },
  );
}

GoRoute _route(String path, Widget Function(GoRouterState) build) => GoRoute(
      path: path,
      pageBuilder: (context, state) => _fadePage(state.pageKey, build(state)),
    );

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthListenable(authBloc),
    redirect: (context, state) {
      final loggedIn = authBloc.state.canEnterApp;
      final goingToApp = state.matchedLocation.startsWith('/app');
      final atAuth =
          state.matchedLocation == '/auth' || state.matchedLocation == '/magic-link';
      if (!loggedIn && goingToApp) return '/auth';
      if (loggedIn && atAuth) return '/app/dashboard';
      return null;
    },
    routes: [
      _route('/', (_) => const LandingScreen()),
      _route('/auth', (_) => const AuthScreen()),
      _route('/magic-link', (_) => const MagicLinkScreen()),
      _route('/privacy', (_) => const PrivacyScreen()),
      _route('/terms', (_) => const TermsScreen()),
      _route('/data', (_) => const DataScreen()),
      _route('/onboarding', (_) => const OnboardingScreen()),
      _route('/wallet-setup', (_) => const WalletSetupScreen()),
      ShellRoute(
        pageBuilder: (context, state, child) => _fadePage(state.pageKey, AppShell(child: child)),
        routes: [
          GoRoute(path: '/app', redirect: (_, __) => '/app/dashboard'),
          _route('/app/dashboard', (_) => const DashboardScreen()),
          _route('/app/transactions', (_) => const TransactionsScreen()),
          _route('/app/transactions/add', (_) => const AddTransactionScreen()),
          _route('/app/transactions/:id',
              (state) => TransactionDetailScreen(transactionId: state.pathParameters['id']!)),
          _route('/app/budgets', (_) => const BudgetsScreen()),
          _route('/app/goals', (_) => const GoalsScreen()),
          _route('/app/insights', (_) => const InsightsScreen()),
          _route('/app/wallet', (_) => const WalletScreen()),
          _route('/app/profile', (_) => const ProfileScreen()),
          _route('/app/customize', (_) => const CustomizeScreen()),
          _route('/app/settings', (_) => const SettingsScreen()),
        ],
      ),
    ],
    errorBuilder: (context, state) => _NotFoundScreen(uri: state.uri.toString()),
  );
}

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this._bloc) {
    _sub = _bloc.stream.listen((_) => notifyListeners());
  }
  final AuthBloc _bloc;
  late final dynamic _sub;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

class _NotFoundScreen extends StatelessWidget {
  final String uri;
  const _NotFoundScreen({required this.uri});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/mascots/duet-calm.png', width: 140, height: 140),
                  const SizedBox(height: 12),
                  Text("Hmm, that page isn't here.",
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(uri,
                      style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 13)),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () => GoRouter.of(context).go('/'),
                    style: ElevatedButton.styleFrom(backgroundColor: primary),
                    child: const Text('Take me home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
