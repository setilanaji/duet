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

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DuetBloc>().state.state;
    if (state == null) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())),
      );
    }

    final categoriesById = {for (final c in state.data.categories) c.id: c};
    final all = [...state.data.transactions].reversed.where((t) {
      final cat = categoriesById[t.categoryId];
      return switch (_filter) {
        'Income' => cat?.kind == CategoryKind.income,
        'Spending' => cat?.kind == CategoryKind.expense,
        _ => true,
      };
    }).toList();

    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));
    final currency = state.data.profile.currency;

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScreenHeader(
          eyebrow: 'Transactions',
          title: 'Transactions',
          subtitle: 'Add, review, and clean up manual entries.',
          actions: [
            if (!wide)
              ElevatedButton.icon(
                onPressed: () => context.go('/app/transactions/add'),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add'),
              ),
          ],
        ),
        _StatsRow(state: state),
        const SizedBox(height: 16),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final f in const ['All', 'Income', 'Spending'])
            DuetPill(label: f, active: f == _filter, onTap: () => setState(() => _filter = f)),
        ]),
        const SizedBox(height: 16),
        DuetCard(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            children: [
              if (wide) const _TableHeader(),
              for (final t in all) _TxListTile(transaction: t, state: state, wide: wide),
              if (all.isEmpty) _EmptyTransactions(filter: _filter),
            ],
          ),
        ),
      ],
    );

    if (!wide) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
        child: main,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: main),
        const SizedBox(width: 18),
        SizedBox(width: 320, child: _SideAddPanel(state: state, currency: currency)),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final DuetState state;
  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    final top = (state.budgets.toList()..sort((a, b) => b.spent.compareTo(a.spent)))
        .where((b) => b.spent > 0)
        .toList();
    final topCat = top.isNotEmpty ? top.first.categoryName : 'None';
    final currency = state.data.profile.currency;
    return DuetGrid(
      spacing: 14,
      runSpacing: 14,
      compactColumns: 2,
      mediumColumns: 4,
      expandedColumns: 4,
      children: [
        DuetKpiCard(
          icon: Icons.payments_rounded,
          label: 'Total spent',
          value: formatMoney(state.summary.spent, currency),
          sub: 'This month',
        ),
        DuetKpiCard(
          icon: Icons.savings_rounded,
          label: 'Income',
          value: formatMoney(state.summary.income, currency),
          accent: DuetTokens.cMint,
          sub: 'This month',
        ),
        DuetKpiCard(
          icon: Icons.local_fire_department_rounded,
          label: 'Top category',
          value: topCat,
          accent: DuetTokens.cCoral,
          sub: 'Highest spend',
        ),
        DuetKpiCard(
          icon: Icons.format_list_numbered_rounded,
          label: 'Count',
          value: '${state.summary.transactionCount}',
          accent: DuetTokens.cLilac,
          sub: 'Entries this month',
        ),
      ],
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(children: const [
        SizedBox(width: 42),
        SizedBox(width: 14),
        Expanded(flex: 3, child: MiniLabel('Merchant')),
        Expanded(flex: 2, child: MiniLabel('Category')),
        Expanded(flex: 2, child: MiniLabel('Account')),
        Expanded(flex: 2, child: MiniLabel('Date')),
        SizedBox(width: 90, child: MiniLabel('Status')),
        SizedBox(width: 110, child: Align(alignment: Alignment.centerRight, child: MiniLabel('Amount'))),
      ]),
    );
  }
}

class _TxListTile extends StatelessWidget {
  final Transaction transaction;
  final DuetState state;
  final bool wide;
  const _TxListTile({required this.transaction, required this.state, required this.wide});

  @override
  Widget build(BuildContext context) {
    final category = state.data.categories.firstWhere(
      (c) => c.id == transaction.categoryId,
      orElse: () => const Category(id: '', name: 'Other', icon: 'circle', color: '#F2F3F5', kind: CategoryKind.expense),
    );
    final account = state.data.accounts.firstWhere(
      (a) => a.id == transaction.accountId,
      orElse: () => const Account(
          id: '', name: 'Account', type: AccountType.cash, balance: 0, color: '#F2F3F5', icon: 'wallet', manualBalance: true),
    );
    final isIncome = category.kind == CategoryKind.income;
    final amountText = '${isIncome ? '+' : '-'}${formatMoney(transaction.amount, state.data.profile.currency)}';

    final statusChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isIncome ? DuetTokens.cMint : DuetTokens.cDuetPink).withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isIncome ? 'Income' : 'Expense',
        style: TextStyle(
          color: isIncome ? DuetTokens.cMint : DuetTokens.cDuetPink,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );

    if (!wide) {
      return ListTile(
        onTap: () => context.go('/app/transactions/${transaction.id}'),
        leading: CategoryIcon(category: category, size: 42),
        title: Text(transaction.merchant, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${category.name} · ${account.name} · ${transaction.date}'),
        trailing: Text(
          amountText,
          style: TextStyle(
              fontWeight: FontWeight.w900, color: isIncome ? DuetTokens.cMint : DuetTokens.cInk),
        ),
      );
    }

    return InkWell(
      onTap: () => context.go('/app/transactions/${transaction.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          CategoryIcon(category: category, size: 38),
          const SizedBox(width: 14),
          Expanded(
            flex: 3,
            child: Text(transaction.merchant,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          Expanded(flex: 2, child: Text(category.name, style: const TextStyle(color: DuetTokens.cSubtle))),
          Expanded(flex: 2, child: Text(account.name, style: const TextStyle(color: DuetTokens.cSubtle))),
          Expanded(flex: 2, child: Text(transaction.date, style: const TextStyle(color: DuetTokens.cSubtle))),
          SizedBox(width: 90, child: Align(alignment: Alignment.centerLeft, child: statusChip)),
          SizedBox(
            width: 110,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                amountText,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: isIncome ? DuetTokens.cMint : DuetTokens.cInk,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _SideAddPanel extends StatefulWidget {
  final DuetState state;
  final CurrencyCode currency;
  const _SideAddPanel({required this.state, required this.currency});

  @override
  State<_SideAddPanel> createState() => _SideAddPanelState();
}

class _SideAddPanelState extends State<_SideAddPanel> {
  final _merchant = TextEditingController();
  final _amount = TextEditingController(text: '0');
  final _note = TextEditingController();
  String _date = DateTime.now().toIso8601String().substring(0, 10);
  String? _accountId;
  String? _categoryId;
  PaymentType _payment = PaymentType.card;

  @override
  void dispose() {
    _merchant.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    _accountId ??= state.data.accounts.firstOrNull?.id;
    _categoryId ??= state.data.categories
        .firstWhere((c) => c.kind == CategoryKind.expense,
            orElse: () => state.data.categories.first)
        .id;

    return DuetCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Expanded(
              child: Text('Add transaction',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
            ),
            const NamedMascot(name: 'add', size: 40),
          ]),
          const SizedBox(height: 12),
          DuetField(label: 'Amount', controller: _amount, keyboardType: TextInputType.number),
          const SizedBox(height: 10),
          DuetField(label: 'Merchant', controller: _merchant),
          const SizedBox(height: 10),
          _DropdownField(
            label: 'Category',
            value: _categoryId,
            options: {for (final c in state.data.categories) c.id: c.name},
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          const SizedBox(height: 10),
          _DropdownField(
            label: 'Account',
            value: _accountId,
            options: {for (final a in state.data.accounts) a.id: a.name},
            onChanged: (v) => setState(() => _accountId = v),
          ),
          const SizedBox(height: 10),
          DuetField(
            label: 'Date',
            controller: TextEditingController(text: _date),
            readOnly: true,
            trailingIcon: Icons.calendar_today_rounded,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.tryParse(_date) ?? DateTime.now(),
                firstDate: DateTime(2023),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setState(() => _date = picked.toIso8601String().substring(0, 10));
              }
            },
          ),
          const SizedBox(height: 12),
          const MiniLabel('Payment type'),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final p in PaymentType.values)
              DuetPill(
                label: p.id,
                active: p == _payment,
                onTap: () => setState(() => _payment = p),
              ),
          ]),
          const SizedBox(height: 12),
          DuetField(
            label: 'Note',
            controller: _note,
            hintText: 'Optional',
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _merchant.clear();
                  _amount.text = '0';
                  _note.clear();
                },
                child: const Text('Draft'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Add'),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  void _submit() {
    final amount = double.tryParse(_amount.text) ?? 0;
    if (amount <= 0 ||
        _merchant.text.trim().isEmpty ||
        _accountId == null ||
        _categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add an amount, merchant, category, and account.')),
      );
      return;
    }
    context.read<DuetBloc>().add(DuetTransactionAdded(Transaction(
          id: '',
          accountId: _accountId!,
          categoryId: _categoryId!,
          amount: amount,
          date: _date,
          merchant: _merchant.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          paymentType: _payment,
        )));
    _merchant.clear();
    _amount.text = '0';
    _note.clear();
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final Map<String, String> options;
  final ValueChanged<String?> onChanged;
  const _DropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
      onTap: () async {
        final picked = await showModalBottomSheet<String>(
          context: context,
          builder: (ctx) => SafeArea(
            child: SizedBox(
              height: 320,
              child: ListView(
                children: [
                  for (final entry in options.entries)
                    ListTile(
                      title: Text(entry.value),
                      onTap: () => Navigator.of(ctx).pop(entry.key),
                    ),
                ],
              ),
            ),
          ),
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
        decoration: BoxDecoration(
          color: DuetTokens.cMist,
          borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
        ),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label,
                    style: const TextStyle(color: DuetTokens.cSubtle, fontWeight: FontWeight.w700, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value == null ? '—' : (options[value!] ?? '—'),
                  style: const TextStyle(
                      color: DuetTokens.cCharcoal, fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ],
            ),
          ),
          const Icon(Icons.expand_more_rounded, color: DuetTokens.cSubtle),
        ]),
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  final String filter;
  const _EmptyTransactions({required this.filter});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final msg = switch (filter) {
      'Income' => 'No income entries yet.',
      'Spending' => 'No spending entries yet.',
      _ => 'No transactions yet.',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 28),
      child: Column(
        children: [
          NamedMascot(name: 'add', size: 88),
          const SizedBox(height: 8),
          Text(msg, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 6),
          const Text('Add one to start your money rhythm.',
              style: TextStyle(color: DuetTokens.cSubtle)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.go('/app/transactions/add'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add transaction'),
            style: ElevatedButton.styleFrom(backgroundColor: primary),
          ),
        ],
      ),
    );
  }
}
