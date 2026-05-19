import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/duet_widgets.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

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
                  const MiniLabel('Terms'),
                  const SizedBox(height: 6),
                  Text('A simple, kind agreement.',
                      style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 18),
                  for (final b in const [
                    'Duet is provided as-is during the MVP. Don\'t rely on it for regulated financial decisions.',
                    'You retain ownership of your data. You can export it as JSON at any time.',
                    'Abusive use of the service (spam, illegal activity) may result in account removal.',
                    'These terms may evolve; we\'ll surface meaningful updates in-app before they take effect.',
                  ])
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
