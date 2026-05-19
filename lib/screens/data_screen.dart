import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/duet_widgets.dart';

class DataScreen extends StatelessWidget {
  const DataScreen({super.key});

  static const _tables = <(String, String, List<String>)>[
    ('profiles', 'Single row per signed-in user.', [
      'displayName · email · avatarInitials · currency',
      'monthStartDay · theme · mascotPose · smartTipsEnabled',
    ]),
    ('accounts', 'Manual balances. Bank linking is post-MVP.', [
      'name · type (cash | card | bank | savings) · balance',
      'color · icon · manualBalance',
    ]),
    ('categories', 'System and user-defined.', [
      'name · icon · color · kind (income | expense)',
    ]),
    ('transactions', 'Manual entries.', [
      'accountId · categoryId · amount · date · merchant',
      'note · paymentType · recurring',
    ]),
    ('budgets', 'Monthly category limits.', [
      'categoryId · monthlyLimit',
    ]),
    ('goals', 'Savings targets.', [
      'title · targetAmount · savedAmount · targetDate · icon · color',
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton(onPressed: () => context.go('/'), child: const Text('← Back')),
                  const SizedBox(height: 8),
                  const MiniLabel('Data model'),
                  const SizedBox(height: 6),
                  Text('What Duet stores, and where.',
                      style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 18),
                  for (final t in _tables) ...[
                    DuetCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.$1,
                              style: const TextStyle(
                                  fontFamily: 'monospace', fontWeight: FontWeight.w900, fontSize: 18)),
                          const SizedBox(height: 6),
                          Text(t.$2),
                          const SizedBox(height: 8),
                          for (final col in t.$3)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('· $col',
                                  style: const TextStyle(
                                      fontFamily: 'monospace', fontSize: 13)),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
