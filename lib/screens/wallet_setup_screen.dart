import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/duet/duet_bloc.dart';
import '../domain/models.dart';
import '../theme/tokens.dart';
import '../widgets/duet_widgets.dart';

class WalletSetupScreen extends StatefulWidget {
  const WalletSetupScreen({super.key});

  @override
  State<WalletSetupScreen> createState() => _WalletSetupScreenState();
}

class _WalletSetupScreenState extends State<WalletSetupScreen> {
  final _name = TextEditingController(text: 'Mia Carter');
  final _budget = TextEditingController(text: '2400');
  CurrencyCode _currency = CurrencyCode.usd;
  int _monthStartDay = 1;
  bool _smartTips = true;

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FB),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => context.go('/onboarding'),
                          icon: const Icon(Icons.chevron_left_rounded, color: DuetTokens.cCharcoal),
                        ),
                      ),
                      Text(
                        'duet',
                        style: TextStyle(
                          color: primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TwoToneTitle(first: 'Set up your', accent: 'wallet'),
                        const SizedBox(height: 8),
                        const Text(
                          'A few details help us personalize your tracker.',
                          style: TextStyle(color: DuetTokens.cSubtle, fontSize: 14, height: 1.4),
                        ),
                        const SizedBox(height: 20),
                        DuetMascotCard(
                          mascotAsset: 'wave',
                          greeting: "Hi, I'm Duet!",
                          message: "I'll help you track smartly and reach your goals.",
                          accent: Icon(Icons.auto_awesome_rounded, color: primary, size: 18),
                        ),
                        const SizedBox(height: 20),
                        DuetField(
                          label: 'Your name',
                          controller: _name,
                          trailingIcon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 12),
                        DuetField(
                          label: 'Monthly budget',
                          controller: _budget,
                          keyboardType: TextInputType.number,
                          trailingIcon: Icons.calendar_today_rounded,
                        ),
                        const SizedBox(height: 12),
                        _CurrencyField(
                          value: _currency,
                          onChanged: (v) => setState(() => _currency = v),
                        ),
                        const SizedBox(height: 12),
                        _MonthStartField(
                          value: _monthStartDay,
                          onChanged: (v) => setState(() => _monthStartDay = v),
                        ),
                        const SizedBox(height: 16),
                        DuetToggleCard(
                          icon: Icons.auto_awesome_rounded,
                          title: 'Smart tips',
                          subtitle: 'Get helpful tips and insights based on your spending.',
                          value: _smartTips,
                          onChanged: (v) => setState(() => _smartTips = v),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _continue,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: const Text('Continue'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _continue() {
    final budget = double.tryParse(_budget.text) ?? 0;
    final bloc = context.read<DuetBloc>();
    bloc.add(DuetProfileChanged((p) => p.copyWith(
          displayName: _name.text.trim().isEmpty ? p.displayName : _name.text.trim(),
          currency: _currency,
          monthStartDay: _monthStartDay,
          smartTipsEnabled: _smartTips,
        )));
    if (budget > 0) {
      bloc.add(DuetAccountAdded(Account(
        id: '',
        name: 'Everyday',
        type: AccountType.card,
        balance: budget,
        color: DuetTokens.duetPink,
        icon: 'wallet',
        manualBalance: true,
      )));
    }
    context.go('/app/dashboard');
  }
}

class _CurrencyField extends StatelessWidget {
  final CurrencyCode value;
  final ValueChanged<CurrencyCode> onChanged;
  const _CurrencyField({required this.value, required this.onChanged});

  static const _labels = {
    CurrencyCode.usd: 'USD — US Dollar',
    CurrencyCode.idr: 'IDR — Indonesian Rupiah',
    CurrencyCode.eur: 'EUR — Euro',
    CurrencyCode.gbp: 'GBP — British Pound',
  };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
      onTap: () async {
        final picked = await showModalBottomSheet<CurrencyCode>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in CurrencyCode.values)
                  ListTile(
                    title: Text(_labels[c]!),
                    onTap: () => Navigator.of(ctx).pop(c),
                  ),
              ],
            ),
          ),
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        decoration: BoxDecoration(
          color: DuetTokens.cMist,
          borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Currency',
                    style: TextStyle(
                      color: DuetTokens.cSubtle,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _labels[value]!,
                    style: const TextStyle(
                      color: DuetTokens.cCharcoal,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.expand_more_rounded, color: DuetTokens.cSubtle),
          ],
        ),
      ),
    );
  }
}

class _MonthStartField extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _MonthStartField({required this.value, required this.onChanged});

  String _ordinal(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    return switch (day % 10) {
      1 => '${day}st',
      2 => '${day}nd',
      3 => '${day}rd',
      _ => '${day}th',
    };
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
      onTap: () async {
        final picked = await showModalBottomSheet<int>(
          context: context,
          builder: (ctx) => SafeArea(
            child: SizedBox(
              height: 240,
              child: ListView.builder(
                itemCount: 28,
                itemBuilder: (_, i) => ListTile(
                  title: Text('${_ordinal(i + 1)} of each month'),
                  onTap: () => Navigator.of(ctx).pop(i + 1),
                ),
              ),
            ),
          ),
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        decoration: BoxDecoration(
          color: DuetTokens.cMist,
          borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Start day',
                    style: TextStyle(
                      color: DuetTokens.cSubtle,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_ordinal(value)} of each month',
                    style: const TextStyle(
                      color: DuetTokens.cCharcoal,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.calendar_today_rounded, color: DuetTokens.cSubtle, size: 20),
          ],
        ),
      ),
    );
  }
}
