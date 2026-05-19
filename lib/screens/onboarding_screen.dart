import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/duet_widgets.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FB),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NamedMascot(name: 'wave', size: 160),
                  const SizedBox(height: 16),
                  const MiniLabel('Welcome'),
                  const SizedBox(height: 6),
                  Text('Money habits, gently.',
                      style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 10),
                  const Text('Add what you spend, watch Duet shape it into a calm rhythm.'),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: () => context.go('/wallet-setup'),
                    child: const Text('Start with a wallet'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => context.go('/app/dashboard'),
                    child: const Text('Skip and explore'),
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
