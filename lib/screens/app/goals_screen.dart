import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/finance.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DuetBloc>().state.state;
    if (state == null) return const Padding(padding: EdgeInsets.all(48), child: Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())));
    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 22, wide ? 0 : 18, wide ? 0 : 22, wide ? 0 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(
            eyebrow: 'Savings',
            title: 'Goals',
            subtitle: 'Targets you\'re shaping over the year.',
            actions: [
              ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: const Text('New goal'),
                onPressed: () => _newGoal(context),
              ),
            ],
          ),
          DuetGrid(
            compactColumns: 1,
            mediumColumns: 2,
            expandedColumns: 3,
            children: [
              for (final g in state.data.goals)
                _GoalCard(goal: g, currency: state.data.profile.currency),
            ],
          ),
        ],
      ),
    );
  }

  void _newGoal(BuildContext context) {
    final title = TextEditingController(text: 'New goal');
    final target = TextEditingController(text: '1000');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add a savings goal'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          TextField(
              controller: target,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target amount')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(target.text) ?? 0;
              context.read<DuetBloc>().add(DuetGoalAdded(Goal(
                    id: '',
                    title: title.text.trim().isEmpty ? 'New goal' : title.text.trim(),
                    targetAmount: amount,
                    savedAmount: 0,
                    targetDate: '2026-12-31',
                    icon: 'shield',
                    color: DuetTokens.mint,
                  )));
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final Goal goal;
  final CurrencyCode currency;
  const _GoalCard({required this.goal, required this.currency});

  @override
  Widget build(BuildContext context) {
    final progress = goal.targetAmount == 0 ? 0.0 : goal.savedAmount / goal.targetAmount;
    return DuetCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: DuetTokens.fromHex(goal.color).withValues(alpha: 0.22),
                shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Icon(Icons.flag_rounded, color: DuetTokens.fromHex(goal.color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(goal.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                Text('By ${goal.targetDate}',
                    style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Text(
            '${formatMoney(goal.savedAmount, currency)} / ${formatMoney(goal.targetAmount, currency)}',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        DuetProgress(value: progress),
        const SizedBox(height: 12),
        Text('${(progress * 100).round()}% complete · keep the rhythm.',
            style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 13)),
      ]),
    );
  }
}
