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

class TransactionDetailScreen extends StatelessWidget {
  final String transactionId;
  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DuetBloc>().state.state;
    if (state == null) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(
          child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator()),
        ),
      );
    }
    final tx = state.data.transactions.firstWhere(
      (t) => t.id == transactionId,
      orElse: () => const Transaction(
        id: '',
        accountId: '',
        categoryId: '',
        amount: 0,
        date: '',
        merchant: '',
        paymentType: PaymentType.card,
      ),
    );
    if (tx.id.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Transaction not found.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.go('/app/transactions'),
              child: const Text('Back to transactions'),
            ),
          ],
        ),
      );
    }

    final category = state.data.categories.firstWhere(
      (c) => c.id == tx.categoryId,
      orElse: () => const Category(
          id: '', name: 'Other', icon: 'circle', color: '#F2F3F5', kind: CategoryKind.expense),
    );
    final account = state.data.accounts.firstWhere(
      (a) => a.id == tx.accountId,
      orElse: () => const Account(
          id: '',
          name: 'Account',
          type: AccountType.cash,
          balance: 0,
          color: '#F2F3F5',
          icon: 'wallet',
          manualBalance: true),
    );
    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 22, wide ? 0 : 12, wide ? 0 : 22, wide ? 0 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!wide)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: DuetTokens.cCharcoal,
                  padding: const EdgeInsets.all(10),
                ),
                onPressed: () => context.go('/app/transactions'),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
            ),
          ScreenHeader(
            eyebrow: category.name,
            title: tx.merchant,
            subtitle: tx.note ?? 'Manual entry · ${tx.date}',
          ),
          SizedBox(
            width: wide ? 680 : double.infinity,
            child: DuetCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${category.kind == CategoryKind.income ? '+' : '-'}${formatMoney(tx.amount, state.data.profile.currency)}',
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 16),
                  _detailRow('Date', tx.date),
                  _detailRow('Category', category.name),
                  _detailRow('Account', account.name),
                  _detailRow('Payment', tx.paymentType.id),
                  if (tx.note != null) _detailRow('Note', tx.note!),
                  const SizedBox(height: 18),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    OutlinedButton(
                      onPressed: () => context.go('/app/transactions'),
                      child: const Text('Back to list'),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: DuetTokens.cCoral),
                      onPressed: () {
                        context.read<DuetBloc>().add(DuetTransactionDeleted(tx.id));
                        context.go('/app/transactions');
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete'),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(color: DuetTokens.cInk, fontSize: 14),
            children: [
              TextSpan(
                text: '$label  ',
                style: const TextStyle(color: DuetTokens.cSubtle, fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: value,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      );
}
