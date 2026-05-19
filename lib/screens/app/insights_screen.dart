import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/finance.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DuetBloc>().state.state;
    if (state == null) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())),
      );
    }
    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));
    final currency = state.data.profile.currency;

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 22, wide ? 0 : 18, wide ? 0 : 22, wide ? 0 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeader(
            eyebrow: 'Insights',
            title: 'Insights',
            subtitle: 'You spent gently this month.',
          ),
          LayoutBuilder(builder: (context, c) {
            final w = c.maxWidth;
            const gap = SizedBox(width: 18);
            const vGap = SizedBox(height: 18);
            if (Breakpoints.isCompact(w)) {
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _MonthlyTrendCard(state: state), vGap,
                _CategoryBreakdownCard(state: state), vGap,
                _SpentLessBanner(state: state), vGap,
                _SmartRecommendations(state: state), vGap,
                _WeeklyRhythmCard(), vGap,
                _DailyHabitsCard(),
              ]);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(flex: 65, child: _MonthlyTrendCard(state: state)),
                  gap,
                  Expanded(flex: 35, child: _CategoryBreakdownCard(state: state)),
                ]),
              ),
              vGap,
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(flex: 65, child: _SpentLessBanner(state: state)),
                  gap,
                  Expanded(flex: 35, child: _SmartRecommendations(state: state)),
                ]),
              ),
              vGap,
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(flex: 65, child: _WeeklyRhythmCard()),
                  gap,
                  Expanded(flex: 35, child: _DailyHabitsCard()),
                ]),
              ),
            ]);
          }),
          const SizedBox(height: 18),
          DuetGrid(
            compactColumns: 1,
            mediumColumns: 3,
            expandedColumns: 3,
            children: [
              DuetKpiCard(
                icon: Icons.trending_down_rounded,
                label: 'vs last week',
                value: '12% less',
                sub: 'Calmer rhythm.',
                accent: DuetTokens.cMint,
              ),
              DuetKpiCard(
                icon: Icons.local_fire_department_rounded,
                label: 'Biggest one',
                value: formatMoney(2380, currency),
                sub: 'Rent · 2026-03-02',
                accent: DuetTokens.cCoral,
              ),
              DuetKpiCard(
                icon: Icons.attach_money_rounded,
                label: 'Avg/day',
                value: formatMoney(state.summary.spent / 30, currency),
                sub: 'Across the month.',
                accent: DuetTokens.cLilac,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthlyTrendCard extends StatelessWidget {
  final DuetState state;
  const _MonthlyTrendCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Monthly spending trend',
            trailing: const DuetPill(label: 'This month', active: true),
          ),
          const SizedBox(height: 16),
          const DuetLineChart(
            values: [180, 240, 160, 380, 220, 470, 290, 360, 240, 410, 300, 200],
            labels: ['1', '3', '5', '7', '9', '11', '13', '15', '17', '19', '21', '23'],
            height: 220,
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  final DuetState state;
  const _CategoryBreakdownCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final slices = state.budgets
        .where((b) => b.spent > 0)
        .map((b) => (color: DuetTokens.fromHex(b.color), value: b.spent))
        .toList();
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Category breakdown'),
          const SizedBox(height: 14),
          Row(
            children: [
              DuetDonut(
                slices: slices,
                size: 130,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MiniLabel('Total spent'),
                    const SizedBox(height: 4),
                    Text(formatMoney(state.summary.spent, state.data.profile.currency),
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final b in state.budgets.take(5))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                                color: DuetTokens.fromHex(b.color), shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(b.categoryName,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          ),
                          Text('${b.percentUsed}%',
                              style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12)),
                        ]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpentLessBanner extends StatelessWidget {
  final DuetState state;
  const _SpentLessBanner({required this.state});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return DuetMascotCard(
      mascotAsset: 'heart',
      greeting: 'You spent 12% less on food this week',
      message: 'Sweet rhythm. Duet is cheering quietly.',
      accent: Icon(Icons.auto_awesome_rounded, color: primary, size: 18),
    );
  }
}

class _SmartRecommendations extends StatelessWidget {
  final DuetState state;
  const _SmartRecommendations({required this.state});

  @override
  Widget build(BuildContext context) {
    final items = const [
      (Icons.restaurant_rounded, 'Cook at home', 'Save \$60 this week by skipping 2 dinners out.', DuetTokens.cSunny),
      (Icons.subscriptions_rounded, 'Track subscriptions', 'Two services renew next week.', DuetTokens.cLilac),
      (Icons.directions_bus_rounded, 'Transit tip', 'Use a weekly pass and save ~\$22.', DuetTokens.cMint),
      (Icons.savings_rounded, 'Set a savings goal', 'You\'re 4% from your monthly goal.', DuetTokens.cDuetPink),
    ];
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Smart recommendations'),
          const SizedBox(height: 12),
          for (final r in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecRow(icon: r.$1, title: r.$2, sub: r.$3, color: r.$4),
            ),
        ],
      ),
    );
  }
}

class _RecRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final Color color;
  const _RecRow({required this.icon, required this.title, required this.sub, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              Text(sub,
                  style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyRhythmCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader(title: 'Weekly rhythm', trailingText: 'This week'),
          SizedBox(height: 16),
          DuetGroupedBarChart(
            groups: [
              (primary: 0.55, secondary: 0.32),
              (primary: 0.78, secondary: 0.40),
              (primary: 0.48, secondary: 0.58),
              (primary: 0.86, secondary: 0.36),
              (primary: 0.62, secondary: 0.74),
              (primary: 0.38, secondary: 0.46),
              (primary: 0.70, secondary: 0.54),
            ],
            labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          ),
        ],
      ),
    );
  }
}

class _DailyHabitsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Generate ~20 weeks of intensity values
    final values = <double>[
      for (var i = 0; i < 140; i++)
        ((i * 17 + 3) % 100) / 100.0,
    ];
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Daily habits', trailingText: 'May 2026'),
          const SizedBox(height: 16),
          DuetHeatmapCalendar(values: values),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('Less',
                  style: TextStyle(color: DuetTokens.cSubtle, fontSize: 11, fontWeight: FontWeight.w700)),
              const SizedBox(width: 6),
              for (final v in const [0.15, 0.35, 0.6, 0.85, 1.0])
                Padding(
                  padding: const EdgeInsets.only(right: 3),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                        Theme.of(context).colorScheme.primary,
                        v,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              const SizedBox(width: 3),
              const Text('More',
                  style: TextStyle(color: DuetTokens.cSubtle, fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
