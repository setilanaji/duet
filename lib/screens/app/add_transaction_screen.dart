import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/duet/duet_bloc.dart';
import '../../domain/models.dart';
import '../../theme/breakpoints.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/duet_widgets.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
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
    final state = context.watch<DuetBloc>().state.state;
    if (state == null) return const Padding(padding: EdgeInsets.all(48), child: Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())));

    _accountId ??= state.data.accounts.firstOrNull?.id;
    _categoryId ??= state.data.categories.firstWhere(
      (c) => c.kind == CategoryKind.expense,
      orElse: () => state.data.categories.first,
    ).id;

    final wide = Breakpoints.isExpanded(Breakpoints.viewport(context));

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 22, wide ? 0 : 18, wide ? 0 : 22, wide ? 0 : 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ScreenHeader(
              eyebrow: 'New entry',
              title: 'Add transaction',
              subtitle: 'Manual entries stay yours and feed the rhythm.',
            ),
            DuetCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _amount,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Amount'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _merchant,
                        decoration: const InputDecoration(labelText: 'Merchant'),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _categoryId,
                        items: [
                          for (final c in state.data.categories)
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                        ],
                        onChanged: (v) => setState(() => _categoryId = v),
                        decoration: const InputDecoration(labelText: 'Category'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _accountId,
                        items: [
                          for (final a in state.data.accounts)
                            DropdownMenuItem(value: a.id, child: Text(a.name)),
                        ],
                        onChanged: (v) => setState(() => _accountId = v),
                        decoration: const InputDecoration(labelText: 'Account'),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
                    controller: TextEditingController(text: _date),
                    onChanged: (v) => _date = v,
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
                  TextField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Note'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final p in PaymentType.values)
                      DuetPill(
                        label: p.id,
                        active: p == _payment,
                        onTap: () => setState(() => _payment = p),
                      ),
                  ]),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const NamedMascot(name: 'add', size: 56),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: () => context.go('/app/transactions'),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () => _submit(context, state),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit(BuildContext context, state) {
    final amount = double.tryParse(_amount.text) ?? 0;
    if (amount <= 0 || _merchant.text.trim().isEmpty || _accountId == null || _categoryId == null) {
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
    context.go('/app/transactions');
  }
}
