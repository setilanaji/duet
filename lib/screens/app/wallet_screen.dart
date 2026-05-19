import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/finance.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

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
          const ScreenHeader(
            eyebrow: 'Wallet',
            title: 'Wallet',
            subtitle: 'Manual accounts now, bank linking later.',
          ),
          DuetCard(
            color: DuetTokens.cBlush,
            shadow: const [],
            child: Row(children: [
              const NamedMascot(name: 'wallet', size: 80),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MiniLabel('Total balance'),
                    Text(formatMoney(state.summary.balance, state.data.profile.currency),
                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const DuetPill(label: 'Manual balances', active: true),
            ]),
          ),
          const SizedBox(height: 18),
          DuetGrid(
            compactColumns: 1,
            mediumColumns: 2,
            expandedColumns: 3,
            children: [
              for (final a in state.data.accounts)
                _AccountCard(account: a, currency: state.data.profile.currency),
            ],
          ),
          const SizedBox(height: 18),
          DuetCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionHeader(title: 'Security note'),
              const SizedBox(height: 6),
              const Text(
                'V1 is manual-first. The schema and account model are ready for bank linking after MVP.',
                style: TextStyle(color: DuetTokens.cSubtle),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;
  final CurrencyCode currency;
  const _AccountCard({required this.account, required this.currency});

  @override
  Widget build(BuildContext context) {
    final color = DuetTokens.fromHex(account.color);
    return DuetCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 48,
          height: 48,
          decoration:
              BoxDecoration(color: color.withValues(alpha: 0.22), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Icon(_iconFor(account), color: color, size: 22),
        ),
        const SizedBox(height: 14),
        Text(account.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(formatMoney(account.balance, currency),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        DuetPill(label: account.type.id),
      ]),
    );
  }

  IconData _iconFor(Account a) => switch (a.type) {
        AccountType.card => Icons.credit_card_rounded,
        AccountType.cash => Icons.payments_rounded,
        AccountType.bank => Icons.account_balance_rounded,
        AccountType.savings => Icons.savings_rounded,
      };
}
