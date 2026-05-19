import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../theme/breakpoints.dart';
import '../theme/tokens.dart';
import '../widgets/duet_widgets.dart';

/// In demo mode the auth flow auto-redirects, so skip the flash and jump
/// straight into the app.
String _openTarget(BuildContext context) =>
    context.read<AuthBloc>().state.canEnterApp ? '/app/dashboard' : '/auth';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Nav(),
              const SizedBox(height: 36),
              wide ? const _HeroWide() : const _HeroNarrow(),
              const SizedBox(height: 56),
              const _FeatureGrid(),
              const SizedBox(height: 56),
              _CTAFooter(),
              const SizedBox(height: 24),
              const _FootLinks(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Nav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'duet',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 30,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Spacer(),
        TextButton(onPressed: () => context.go(_openTarget(context)), child: const Text('Sign in')),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => context.go(_openTarget(context)),
          child: const Text('Start free'),
        ),
      ],
    );
  }
}

class _HeroWide extends StatelessWidget {
  const _HeroWide();
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(child: _HeroCopy()),
        const SizedBox(width: 32),
        Expanded(child: _HeroVisual()),
      ],
    );
  }
}

class _HeroNarrow extends StatelessWidget {
  const _HeroNarrow();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _HeroCopy(),
        const SizedBox(height: 24),
        _HeroVisual(),
      ],
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DuetPill(label: 'Personal finance, kindly'),
        const SizedBox(height: 18),
        Text(
          'Money habits that feel like a sweet duet.',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 48, height: 1.05),
        ),
        const SizedBox(height: 16),
        const Text(
          'Track spending, build budgets, and let Duet whisper gentle insights. Manual-first, mascot-led, and built for the way you actually think about money.',
          style: TextStyle(fontSize: 16, color: DuetTokens.cSubtle, height: 1.5),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(onPressed: () => context.go(_openTarget(context)), child: const Text('Open the app')),
            OutlinedButton(onPressed: () => context.go('/data'), child: const Text('See the data model')),
          ],
        ),
      ],
    );
  }
}

class _HeroVisual extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DuetCard(
      color: Colors.white,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const NamedMascot(name: 'wave', size: 110),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  MiniLabel('March balance'),
                  SizedBox(height: 6),
                  Text('\$8,942', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
                  SizedBox(height: 8),
                  Text('Spending below your usual rhythm.',
                      style: TextStyle(color: DuetTokens.cSubtle)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 24),
          const DuetGroupedBarChart(
            groups: [
              (primary: 0.6, secondary: 0.4),
              (primary: 0.78, secondary: 0.45),
              (primary: 0.5, secondary: 0.62),
              (primary: 0.82, secondary: 0.38),
              (primary: 0.65, secondary: 0.72),
              (primary: 0.42, secondary: 0.55),
              (primary: 0.7, secondary: 0.5),
            ],
            labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
          ),
          const SizedBox(height: 18),
          const Wrap(spacing: 8, runSpacing: 8, children: [
            DuetPill(label: 'Food 36%', active: true),
            DuetPill(label: 'Home 28%'),
            DuetPill(label: 'Fun 14%'),
            DuetPill(label: 'Transport 9%'),
          ]),
        ],
      ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();
  @override
  Widget build(BuildContext context) {
    return DuetGrid(
      compactColumns: 1,
      mediumColumns: 3,
      expandedColumns: 3,
      children: [
        _featureCard('Manual-first', 'Add transactions in seconds. No bank link guesswork.'),
        _featureCard('Rules-based insights', 'Predictable nudges from your real activity.'),
        _featureCard('One brain, two screens', 'Same shape on mobile and desktop, always in sync.'),
      ],
    );
  }

  Widget _featureCard(String title, String body) => DuetCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const MiniLabel('Why duet'),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(color: DuetTokens.cSubtle)),
          ],
        ),
      );
}

class _CTAFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DuetCard(
      color: DuetTokens.cBlush,
      shadow: const [],
      padding: const EdgeInsets.all(32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ready when you are.',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sign in with a magic link and Duet meets you on web or mobile.',
                  style: TextStyle(color: DuetTokens.cSubtle),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(onPressed: () => context.go(_openTarget(context)), child: const Text('Open Duet')),
        ],
      ),
    );
  }
}

class _FootLinks extends StatelessWidget {
  const _FootLinks();
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 18,
      runSpacing: 8,
      children: [
        TextButton(onPressed: () => context.go('/privacy'), child: const Text('Privacy')),
        TextButton(onPressed: () => context.go('/terms'), child: const Text('Terms')),
        TextButton(onPressed: () => context.go('/data'), child: const Text('Data model')),
        const Text('© 2026 Duet', style: TextStyle(color: DuetTokens.cSubtle)),
      ],
    );
  }
}
