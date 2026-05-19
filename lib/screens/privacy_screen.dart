import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/duet_widgets.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _StaticPage(
      eyebrow: 'Privacy',
      title: 'Your data stays yours.',
      bullets: const [
        'Duet stores your manual entries in Supabase tables protected by row-level security. Only your signed-in account can read or write them.',
        'No bank credentials are collected in the current MVP.',
        'Magic-link sign in is the only auth path. We do not store passwords.',
        'You can export everything as JSON or delete your account from Settings.',
      ],
    );
  }
}

class _StaticPage extends StatelessWidget {
  final String eyebrow;
  final String title;
  final List<String> bullets;
  const _StaticPage({required this.eyebrow, required this.title, required this.bullets});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton(onPressed: () => context.go('/'), child: const Text('← Back')),
                  const SizedBox(height: 8),
                  MiniLabel(eyebrow),
                  const SizedBox(height: 6),
                  Text(title, style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 18),
                  for (final b in bullets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DuetCard(child: Text(b)),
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
