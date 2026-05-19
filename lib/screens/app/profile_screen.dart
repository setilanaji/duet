import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/finance.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DuetBloc>().state.state;
    if (state == null) return const Padding(padding: EdgeInsets.all(48), child: Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())));
    final profile = state.data.profile;
    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 22, wide ? 0 : 18, wide ? 0 : 22, wide ? 0 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeader(
            eyebrow: 'Profile',
            title: 'Profile',
            subtitle: 'Account, streaks, and achievements.',
          ),
          DuetGrid(
            compactColumns: 1,
            mediumColumns: 2,
            expandedColumns: 2,
            children: [
              DuetCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const NamedMascot(name: 'profile', size: 80),
                    const Spacer(),
                    CircleAvatarBadge(initials: profile.avatarInitials),
                  ]),
                  const SizedBox(height: 12),
                  Text(profile.displayName,
                      style: Theme.of(context).textTheme.headlineSmall),
                  Text(profile.email,
                      style: const TextStyle(color: DuetTokens.cSubtle)),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Display name'),
                    controller: TextEditingController(text: profile.displayName),
                    onSubmitted: (v) => context
                        .read<DuetBloc>()
                        .add(DuetProfileChanged((p) => p.copyWith(displayName: v))),
                  ),
                ]),
              ),
              DuetCard(
                child: DuetGrid(
                  compactColumns: 2,
                  mediumColumns: 2,
                  expandedColumns: 4,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatBlock(
                      label: 'Balance',
                      value: formatMoney(state.summary.balance, profile.currency),
                    ),
                    StatBlock(
                      label: 'Saved',
                      value: '${state.summary.savingsProgress}%',
                      accent: DuetTokens.cMint,
                    ),
                    const StatBlock(label: 'Streak', value: '14 days'),
                    StatBlock(
                      label: 'Insights',
                      value: '${state.insights.length}',
                      accent: DuetTokens.cLilac,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          DuetCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Achievements', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(spacing: 12, runSpacing: 12, children: [
                for (final badge in const ['Budget buddy', 'Smart saver', 'On track'])
                  SizedBox(
                    width: 220,
                    child: DuetSoftCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(badge, style: const TextStyle(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        const Text('Unlocked through steady habit moments.',
                            style: TextStyle(color: DuetTokens.cSubtle, fontSize: 12)),
                      ]),
                    ),
                  ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}
