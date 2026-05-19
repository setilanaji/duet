import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/finance.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DuetBloc>().state.state;
    if (state == null) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())),
      );
    }

    final currency = state.data.profile.currency;
    final totalBudget = state.data.budgets.fold<double>(0, (s, b) => s + b.monthlyLimit);
    final spent = state.summary.spent;
    final left = (totalBudget - spent).clamp(0.0, double.infinity);
    final percentUsed = totalBudget == 0 ? 0 : ((spent / totalBudget) * 100).round();
    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 22, wide ? 0 : 18, wide ? 0 : 22, wide ? 0 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeader(
            eyebrow: 'Budgets & Goals',
            title: 'Budgets & Goals',
            subtitle: 'Category limits and savings targets, kept gentle.',
          ),
          _OverviewRow(
            budget: totalBudget,
            spent: spent,
            left: left,
            percent: percentUsed,
            currency: currency,
          ),
          const SizedBox(height: 18),
          _SectionTitle(title: 'Category budgets'),
          const SizedBox(height: 12),
          _CategoryGrid(state: state),
          const SizedBox(height: 18),
          _SectionTitle(title: 'Savings goals'),
          const SizedBox(height: 12),
          _GoalRings(state: state),
          const SizedBox(height: 18),
          _SectionTitle(title: 'Monthly rhythm'),
          const SizedBox(height: 12),
          _MonthlyRhythmCard(),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }
}

class _OverviewRow extends StatelessWidget {
  final double budget;
  final double spent;
  final double left;
  final int percent;
  final CurrencyCode currency;
  const _OverviewRow({
    required this.budget,
    required this.spent,
    required this.left,
    required this.percent,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final overspent = percent > 100;
    final pct = percent.clamp(0, 100);
    return DuetGrid(
      compactColumns: 1,
      mediumColumns: 3,
      expandedColumns: 3,
      children: [
        DuetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MiniLabel('Monthly budget overview'),
              const SizedBox(height: 10),
              Text(formatMoney(budget, currency),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        DuetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MiniLabel('Spent'),
              const SizedBox(height: 10),
              Text(formatMoney(spent, currency),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              DuetPill(
                label: '$pct% used',
                active: !overspent,
              ),
            ],
          ),
        ),
        DuetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MiniLabel('Left'),
              const SizedBox(height: 10),
              Text(formatMoney(left, currency),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: overspent ? DuetTokens.cCoral : DuetTokens.cMint,
                  )),
              const SizedBox(height: 6),
              Text(overspent ? 'Overspent — soften the rest.' : 'On track for the month.',
                  style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final DuetState state;
  const _CategoryGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    return DuetGrid(
      compactColumns: 1,
      mediumColumns: 2,
      expandedColumns: 3,
      children: [
        for (final b in state.budgets)
          _CategoryBudgetCard(progress: b, currency: state.data.profile.currency),
      ],
    );
  }
}

class _CategoryBudgetCard extends StatelessWidget {
  final BudgetProgress progress;
  final CurrencyCode currency;
  const _CategoryBudgetCard({required this.progress, required this.currency});

  @override
  Widget build(BuildContext context) {
    final accent = DuetTokens.fromHex(progress.color);
    final color = switch (progress.status) {
      BudgetStatus.over => DuetTokens.cCoral,
      BudgetStatus.near => DuetTokens.cSunny,
      BudgetStatus.healthy => Theme.of(context).colorScheme.primary,
    };
    final pct = progress.percentUsed.clamp(0, 999);
    return DuetCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
              child: Center(
                child: Text(progress.categoryName.isNotEmpty ? progress.categoryName[0] : '·',
                    style: TextStyle(color: accent, fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(progress.categoryName,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  Text(
                    '${formatMoney(progress.spent, currency)} / ${formatMoney(progress.monthlyLimit, currency)}',
                    style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12),
                  ),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 14),
          DuetProgress(value: pct / 100, color: color, height: 12),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                progress.status == BudgetStatus.over ? 'Over by $pct%' : '$pct% used',
                style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const Text('~12 days left',
                  style: TextStyle(color: DuetTokens.cSubtle, fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalRings extends StatelessWidget {
  final DuetState state;
  const _GoalRings({required this.state});

  @override
  Widget build(BuildContext context) {
    return DuetGrid(
      compactColumns: 1,
      mediumColumns: 2,
      expandedColumns: 3,
      children: [
        for (final g in state.data.goals)
          _GoalRingCard(goal: g, currency: state.data.profile.currency),
        _AddGoalCard(),
      ],
    );
  }
}

class _GoalRingCard extends StatelessWidget {
  final Goal goal;
  final CurrencyCode currency;
  const _GoalRingCard({required this.goal, required this.currency});

  @override
  Widget build(BuildContext context) {
    final color = DuetTokens.fromHex(goal.color);
    final pct = goal.targetAmount == 0 ? 0.0 : goal.savedAmount / goal.targetAmount;
    return DuetCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: DuetRingProgress(
              value: pct,
              size: 110,
              stroke: 14,
              color: color,
              center: Text(
                '${(pct * 100).round()}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 20),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(goal.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          const SizedBox(height: 4),
          Text('${formatMoney(goal.savedAmount, currency)} of ${formatMoney(goal.targetAmount, currency)}',
              style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12)),
        ],
      ),
    );
  }
}

class _AddGoalCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DuetTokens.radiusLg),
        border: Border.all(color: DuetTokens.cBorder, style: BorderStyle.solid, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 110,
              height: 110,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, color: primary, size: 40),
            ),
          ),
          const SizedBox(height: 12),
          const Text('New goal', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          const SizedBox(height: 4),
          const Text('Set a target you want to grow toward.',
              style: TextStyle(color: DuetTokens.cSubtle, fontSize: 12)),
        ],
      ),
    );
  }
}

class _MonthlyRhythmCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader(title: 'Income vs spending', trailingText: 'May 2026'),
          SizedBox(height: 16),
          DuetLineChart(
            values: [200, 380, 260, 540, 380, 620, 480, 700, 540, 760, 600, 820],
            labels: ['1', '3', '5', '7', '9', '11', '13', '15', '17', '19', '21', '23'],
            height: 220,
          ),
        ],
      ),
    );
  }
}
