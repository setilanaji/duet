import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/duet/duet_bloc.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
            eyebrow: 'Settings',
            title: 'Settings',
            subtitle: 'Preferences, export, privacy, and reset.',
          ),
          DuetGrid(
            compactColumns: 1,
            mediumColumns: 2,
            expandedColumns: 2,
            children: [
              DuetCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatarBadge(initials: profile.avatarInitials, size: 64),
                  const SizedBox(height: 12),
                  Text(profile.displayName,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const Text('Personal plan',
                      style: TextStyle(color: DuetTokens.cSubtle)),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reset demo data'),
                    onPressed: () =>
                        context.read<DuetBloc>().add(const DuetResetRequested()),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign out'),
                    onPressed: () {
                      context.read<AuthBloc>().add(const AuthSignedOut());
                      context.go('/');
                    },
                  ),
                ]),
              ),
              DuetCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SectionHeader(title: 'Preferences'),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<CurrencyCode>(
                    initialValue: profile.currency,
                    items: [
                      for (final c in CurrencyCode.values)
                        DropdownMenuItem(value: c, child: Text(c.code)),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      context.read<DuetBloc>().add(DuetProfileChanged((p) => p.copyWith(currency: v)));
                    },
                    decoration: const InputDecoration(labelText: 'Currency'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Monthly start day (1-28)'),
                    controller: TextEditingController(text: '${profile.monthStartDay}'),
                    keyboardType: TextInputType.number,
                    onSubmitted: (v) {
                      final day = int.tryParse(v) ?? profile.monthStartDay;
                      context.read<DuetBloc>().add(DuetProfileChanged(
                          (p) => p.copyWith(monthStartDay: day.clamp(1, 28))));
                    },
                  ),
                  const SizedBox(height: 14),
                  DuetToggleCard(
                    icon: Icons.auto_awesome_rounded,
                    title: 'Smart tips',
                    subtitle: 'Rules-based nudges from your real activity.',
                    value: profile.smartTipsEnabled,
                    onChanged: (v) => context
                        .read<DuetBloc>()
                        .add(DuetProfileChanged((p) => p.copyWith(smartTipsEnabled: v))),
                  ),
                  const Divider(height: 24),
                  Row(children: [
                    const Expanded(child: Text('Privacy & Security', style: TextStyle(fontWeight: FontWeight.w700))),
                    const DuetPill(label: 'Magic link'),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Expanded(child: Text('Connected accounts', style: TextStyle(fontWeight: FontWeight.w700))),
                    const DuetPill(label: 'Manual only'),
                  ]),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Export data (JSON)'),
                    onPressed: () => _exportJson(context),
                  ),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _exportJson(BuildContext context) {
    final payload = context.read<DuetBloc>().buildExportPayload();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Your data, as JSON'),
        content: SizedBox(
          width: 520,
          height: 360,
          child: SingleChildScrollView(
            child: SelectableText(payload,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }
}
