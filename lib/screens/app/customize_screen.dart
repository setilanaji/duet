import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class CustomizeScreen extends StatelessWidget {
  const CustomizeScreen({super.key});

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
            eyebrow: 'Customize',
            title: 'Customize',
            subtitle: 'Tune Duet to your preferred look.',
          ),
          DuetGrid(
            compactColumns: 1,
            mediumColumns: 2,
            expandedColumns: 2,
            children: [
              DuetCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const MiniLabel('Your look'),
                  const SizedBox(height: 12),
                  Center(child: Mascot(pose: profile.mascotPose, size: 140)),
                  const SizedBox(height: 12),
                  Text('${profile.theme.id} dashboard',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text(
                      'Theme and mascot save with your profile.',
                      style: TextStyle(color: DuetTokens.cSubtle)),
                ]),
              ),
              DuetCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SectionHeader(title: 'Theme color'),
                  const SizedBox(height: 12),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    for (final theme in ThemeName.values)
                      _Swatch(
                        themeName: theme,
                        selected: profile.theme == theme,
                        onTap: () => context
                            .read<DuetBloc>()
                            .add(DuetProfileChanged((p) => p.copyWith(theme: theme))),
                      ),
                  ]),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Mascot pose'),
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final pose in MascotPose.values)
                      DuetPill(
                        label: pose.id,
                        active: profile.mascotPose == pose,
                        onTap: () => context
                            .read<DuetBloc>()
                            .add(DuetProfileChanged((p) => p.copyWith(mascotPose: pose))),
                      ),
                  ]),
                  const SizedBox(height: 24),
                  DuetToggleCard(
                    icon: Icons.auto_awesome_rounded,
                    title: 'Smart tips',
                    subtitle: 'Rules-based nudges from your real activity.',
                    value: profile.smartTipsEnabled,
                    onChanged: (v) => context
                        .read<DuetBloc>()
                        .add(DuetProfileChanged((p) => p.copyWith(smartTipsEnabled: v))),
                  ),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final ThemeName themeName;
  final bool selected;
  final VoidCallback onTap;
  const _Swatch({required this.themeName, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = DuetThemePalette.byId[themeName.id]!;
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 100,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: selected ? palette.primary : DuetTokens.cBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(colors: [palette.primary, palette.primaryContainer]),
            ),
          ),
          const SizedBox(height: 8),
          Text(themeName.id, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}
