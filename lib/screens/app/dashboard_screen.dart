import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/finance.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));
    final state = context.watch<DuetBloc>().state;

    if (state.state == null) {
      return const Padding(padding: EdgeInsets.all(48), child: Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())));
    }

    final s = state.state!;
    final profile = s.data.profile;

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 22, wide ? 0 : 18, wide ? 0 : 22, wide ? 0 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(
            eyebrow: 'Personal MVP',
            title: 'Hello, ${profile.displayName.split(' ').first}',
            subtitle: 'Your money rhythm updates as you log.',
            actions: [
              SizedBox(
                width: 160,
                child: DropdownButtonFormField<String>(
                  initialValue: s.month,
                  items: const [
                    DropdownMenuItem(value: '2026-03', child: Text('March 2026')),
                    DropdownMenuItem(value: '2026-02', child: Text('February 2026')),
                  ],
                  onChanged: (v) =>
                      v == null ? null : context.read<DuetBloc>().add(DuetMonthChanged(v)),
                  decoration: const InputDecoration(isDense: true),
                ),
              ),
              OutlinedButton(
                onPressed: () => _exportJson(context),
                child: const Text('Export'),
              ),
            ],
          ),
          _DashboardGrid(state: s),
        ],
      ),
    );
  }

  void _exportJson(BuildContext context) {
    final payload = context.read<DuetBloc>().buildExportPayload();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export'),
        content: SizedBox(
          width: 480,
          height: 320,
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

class _DashboardGrid extends StatelessWidget {
  final DuetState state;
  const _DashboardGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final balance = _BalanceCard(state: s);
    final mix = _SpendingMix(state: s);
    final weekly = _WeeklyRhythm();
    final tip = _TipPanel(state: s);
    final budgets = _BudgetPreview(state: s);
    final recent = _RecentTransactions(state: s);

    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      // Compact: single column.
      if (Breakpoints.isCompact(w)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            balance, const SizedBox(height: 16),
            mix, const SizedBox(height: 16),
            weekly, const SizedBox(height: 16),
            tip, const SizedBox(height: 16),
            budgets, const SizedBox(height: 16),
            recent,
          ],
        );
      }
      // Medium + expanded: paired rows with flex weights.
      // Balance + mix (60/40), weekly + tip (60/40), budgets + recent (50/50).
      const gap = SizedBox(width: 18);
      const vGap = SizedBox(height: 18);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(flex: 6, child: balance),
              gap,
              Expanded(flex: 4, child: mix),
            ]),
          ),
          vGap,
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(flex: 6, child: weekly),
              gap,
              Expanded(flex: 4, child: tip),
            ]),
          ),
          vGap,
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: budgets),
              gap,
              Expanded(child: recent),
            ]),
          ),
        ],
      );
    });
  }
}

class _BalanceCard extends StatelessWidget {
  final DuetState state;
  const _BalanceCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MiniLabel('Total balance'),
                    const SizedBox(height: 6),
                    Text(formatMoney(s.summary.balance, s.data.profile.currency),
                        style:
                            const TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => context.go('/app/transactions/add'),
                child: const Text('Add transaction'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: StatBlock(
                label: 'Income',
                value: formatMoney(s.summary.income, s.data.profile.currency),
                accent: DuetTokens.cMint,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatBlock(
                label: 'Spent',
                value: formatMoney(s.summary.spent, s.data.profile.currency),
                accent: DuetTokens.cDuetPink,
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _SpendingMix extends StatelessWidget {
  final DuetState state;
  const _SpendingMix({required this.state});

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
          const SectionHeader(title: 'Spending mix'),
          const SizedBox(height: 14),
          Center(
            child: DuetDonut(
              slices: slices,
              size: 160,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiniLabel('This month'),
                  const SizedBox(height: 4),
                  Text(formatMoney(state.summary.spent, state.data.profile.currency),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in state.budgets.take(4))
                DuetPill(label: '${b.categoryName} ${b.percentUsed}%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyRhythm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader(title: 'Weekly activity', trailingText: '12% calmer'),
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
          SizedBox(height: 12),
          Row(children: [
            _Legend(color: DuetTokens.cDuetPink, label: 'Income'),
            SizedBox(width: 14),
            _Legend(color: DuetTokens.cLime, label: 'Spending'),
          ]),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12, color: DuetTokens.cSubtle, fontWeight: FontWeight.w700)),
    ]);
  }
}

class _TipPanel extends StatelessWidget {
  final DuetState state;
  const _TipPanel({required this.state});

  @override
  Widget build(BuildContext context) {
    final tip = state.insights.isNotEmpty
        ? state.insights.first.message
        : 'Duet is ready for your next check-in.';
    final primary = Theme.of(context).colorScheme.primary;
    return DuetMascotCard(
      mascotAsset: 'success',
      greeting: "Duet tip",
      message: tip,
      accent: Icon(Icons.auto_awesome_rounded, color: primary, size: 18),
    );
  }
}

class _BudgetPreview extends StatelessWidget {
  final DuetState state;
  const _BudgetPreview({required this.state});

  @override
  Widget build(BuildContext context) {
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Budgets',
            trailing: TextButton(
              onPressed: () => context.go('/app/budgets'),
              child: const Text('View all'),
            ),
          ),
          const SizedBox(height: 8),
          for (final b in state.budgets.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(b.categoryName,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    Text(
                      '${formatMoney(b.spent, state.data.profile.currency)} / ${formatMoney(b.monthlyLimit, state.data.profile.currency)}',
                      style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 13),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  DuetProgress(
                    value: b.percentUsed / 100,
                    color: switch (b.status) {
                      BudgetStatus.over => DuetTokens.cCoral,
                      BudgetStatus.near => DuetTokens.cSunny,
                      BudgetStatus.healthy => Theme.of(context).colorScheme.primary,
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentTransactions extends StatelessWidget {
  final DuetState state;
  const _RecentTransactions({required this.state});

  @override
  Widget build(BuildContext context) {
    final tx = [...state.data.transactions].reversed.take(5).toList();
    return DuetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Recent transactions',
            trailing: TextButton(
              onPressed: () => context.go('/app/transactions'),
              child: const Text('See all'),
            ),
          ),
          const SizedBox(height: 8),
          for (final t in tx) ...[
            _TxRow(transaction: t, state: state),
            const Divider(height: 1, color: DuetTokens.cBorder),
          ],
        ],
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  final Transaction transaction;
  final DuetState state;
  const _TxRow({required this.transaction, required this.state});

  @override
  Widget build(BuildContext context) {
    final category = state.data.categories.firstWhere(
      (c) => c.id == transaction.categoryId,
      orElse: () => const Category(id: '', name: 'Other', icon: 'circle', color: '#F2F3F5', kind: CategoryKind.expense),
    );
    final isIncome = category.kind == CategoryKind.income;
    return InkWell(
      onTap: () => context.go('/app/transactions/${transaction.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CategoryIcon(category: category, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaction.merchant, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${category.name} · ${transaction.date}',
                      style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12)),
                ],
              ),
            ),
            Text(
              '${isIncome ? '+' : '-'}${formatMoney(transaction.amount, state.data.profile.currency)}',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: isIncome ? DuetTokens.cMint : DuetTokens.cInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
