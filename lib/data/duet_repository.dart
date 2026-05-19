import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uuid/uuid.dart';

import '../domain/models.dart';
import '../domain/seed.dart';

const String _kStorageKey = 'duet.mvp.state.v1';
const int _kSchemaVersion = 1;

abstract class DuetRepository {
  Future<DuetData> load();
  Future<void> save(DuetData data);
  Future<void> reset();
}

class LocalDuetRepository implements DuetRepository {
  @override
  Future<DuetData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw == null) return duetSeedData;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if ((json['schemaVersion'] as int?) != _kSchemaVersion) return duetSeedData;
      return DuetData.fromJson(json['data'] as Map<String, dynamic>);
    } catch (_) {
      return duetSeedData;
    }
  }

  @override
  Future<void> save(DuetData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kStorageKey,
      jsonEncode({'schemaVersion': _kSchemaVersion, 'data': data.toJson()}),
    );
  }

  @override
  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kStorageKey);
  }
}

/// Repository backed by the Supabase tables defined in supabase/schema.sql.
/// Reads all tables for the signed-in user, applies a save by diffing locally
/// and upserting/deleting per table. On any failure load() falls back to the
/// seed dataset so the UI keeps rendering.
class SupabaseDuetRepository implements DuetRepository {
  final sb.SupabaseClient _client;
  final String _userId;
  final String _email;
  final _uuid = const Uuid();
  DuetData? _lastSaved;

  SupabaseDuetRepository(this._client, this._userId, this._email);

  @override
  Future<DuetData> load() async {
    try {
      Profile profile;
      final profileRow = await _client
          .from('profiles')
          .select()
          .eq('id', _userId)
          .maybeSingle();
      if (profileRow == null) {
        profile = await _bootstrapProfile();
      } else {
        profile = _profileFromRow(profileRow);
      }

      final accountsRows = await _client.from('accounts').select().eq('user_id', _userId);
      final categoriesRows = await _client.from('categories').select().or('user_id.eq.$_userId,user_id.is.null');
      final txRows = await _client.from('transactions').select().eq('user_id', _userId);
      final budgetRows = await _client.from('budgets').select().eq('user_id', _userId);
      final goalRows = await _client.from('goals').select().eq('user_id', _userId);

      final accounts = (accountsRows as List).map(_accountFromRow).toList();
      final categories = (categoriesRows as List).map(_categoryFromRow).toList();
      final transactions = (txRows as List).map(_transactionFromRow).toList();
      final budgets = (budgetRows as List).map(_budgetFromRow).toList();
      final goals = (goalRows as List).map(_goalFromRow).toList();

      // If the account is new (no data anywhere), seed it once so the UI has content.
      if (accounts.isEmpty && transactions.isEmpty && categories.isEmpty) {
        final seeded = duetSeedData.copyWith(profile: profile);
        await save(seeded);
        return seeded;
      }

      final data = DuetData(
        profile: profile,
        accounts: accounts,
        categories: categories,
        transactions: transactions,
        budgets: budgets,
        goals: goals,
      );
      _lastSaved = data;
      return data;
    } catch (_) {
      return duetSeedData;
    }
  }

  Future<Profile> _bootstrapProfile() async {
    final seed = duetSeedData.profile;
    final row = {
      'id': _userId,
      'display_name': seed.displayName,
      'email': _email,
      'avatar_initials': _email.isNotEmpty ? '${_email.substring(0, 1).toUpperCase()}U' : 'DU',
      'currency': seed.currency.code,
      'month_start_day': seed.monthStartDay,
      'theme': seed.theme.id,
      'mascot_pose': seed.mascotPose.id,
      'smart_tips_enabled': seed.smartTipsEnabled,
    };
    await _client.from('profiles').insert(row);
    return _profileFromRow(row);
  }

  @override
  Future<void> save(DuetData data) async {
    final previous = _lastSaved;

    await _client.from('profiles').upsert({
      'id': _userId,
      'display_name': data.profile.displayName,
      'email': data.profile.email,
      'avatar_initials': data.profile.avatarInitials,
      'currency': data.profile.currency.code,
      'month_start_day': data.profile.monthStartDay,
      'theme': data.profile.theme.id,
      'mascot_pose': data.profile.mascotPose.id,
      'smart_tips_enabled': data.profile.smartTipsEnabled,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });

    await _syncCollection<Account>(
      table: 'accounts',
      previous: previous?.accounts ?? const [],
      next: data.accounts,
      idOf: (a) => a.id,
      toRow: _accountToRow,
    );

    await _syncCollection<Category>(
      table: 'categories',
      previous: previous?.categories ?? const [],
      next: data.categories,
      idOf: (c) => c.id,
      toRow: _categoryToRow,
    );

    await _syncCollection<Transaction>(
      table: 'transactions',
      previous: previous?.transactions ?? const [],
      next: data.transactions,
      idOf: (t) => t.id,
      toRow: _transactionToRow,
    );

    await _syncCollection<Budget>(
      table: 'budgets',
      previous: previous?.budgets ?? const [],
      next: data.budgets,
      idOf: (b) => b.id,
      toRow: _budgetToRow,
    );

    await _syncCollection<Goal>(
      table: 'goals',
      previous: previous?.goals ?? const [],
      next: data.goals,
      idOf: (g) => g.id,
      toRow: _goalToRow,
    );

    _lastSaved = data;
  }

  Future<void> _syncCollection<T>({
    required String table,
    required List<T> previous,
    required List<T> next,
    required String Function(T) idOf,
    required Map<String, dynamic> Function(T) toRow,
  }) async {
    final nextIds = next.map(idOf).toSet();
    final removed = previous.where((p) => !nextIds.contains(idOf(p))).map(idOf).toList();

    if (next.isNotEmpty) {
      final rows = next.map(toRow).toList();
      await _client.from(table).upsert(rows);
    }
    for (final id in removed) {
      if (_isUuid(id)) {
        await _client.from(table).delete().eq('id', id);
      }
    }
  }

  @override
  Future<void> reset() async {
    for (final table in const ['transactions', 'budgets', 'goals', 'accounts', 'categories']) {
      await _client.from(table).delete().eq('user_id', _userId);
    }
    _lastSaved = null;
  }

  bool _isUuid(String value) =>
      RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false)
          .hasMatch(value);

  String _ensureUuid(String id) => _isUuid(id) ? id : _uuid.v4();

  Profile _profileFromRow(Map<String, dynamic> row) => Profile(
        id: row['id'] as String,
        displayName: row['display_name'] as String? ?? 'Duet User',
        email: row['email'] as String? ?? _email,
        avatarInitials: row['avatar_initials'] as String? ?? 'DU',
        currency: CurrencyCodeX.fromCode(row['currency'] as String? ?? 'USD'),
        monthStartDay: (row['month_start_day'] as num?)?.toInt() ?? 1,
        theme: ThemeNameX.fromId(row['theme'] as String? ?? 'duet-pink'),
        mascotPose: MascotPoseX.fromId(row['mascot_pose'] as String? ?? 'wave'),
        smartTipsEnabled: row['smart_tips_enabled'] as bool? ?? true,
      );

  Account _accountFromRow(dynamic raw) {
    final row = raw as Map<String, dynamic>;
    return Account(
      id: row['id'] as String,
      name: row['name'] as String,
      type: AccountTypeX.fromId(row['type'] as String),
      balance: (row['balance'] as num).toDouble(),
      color: row['color'] as String? ?? '#FF4FA3',
      icon: row['icon'] as String? ?? 'wallet',
      manualBalance: row['manual_balance'] as bool? ?? true,
    );
  }

  Map<String, dynamic> _accountToRow(Account a) => {
        'id': _ensureUuid(a.id),
        'user_id': _userId,
        'name': a.name,
        'type': a.type.id,
        'balance': a.balance,
        'color': a.color,
        'icon': a.icon,
        'manual_balance': a.manualBalance,
      };

  Category _categoryFromRow(dynamic raw) {
    final row = raw as Map<String, dynamic>;
    return Category(
      id: row['id'] as String,
      name: row['name'] as String,
      icon: row['icon'] as String? ?? 'circle',
      color: row['color'] as String? ?? '#FFE6F0',
      kind: CategoryKindX.fromId(row['kind'] as String),
    );
  }

  Map<String, dynamic> _categoryToRow(Category c) => {
        'id': _ensureUuid(c.id),
        'user_id': _userId,
        'name': c.name,
        'icon': c.icon,
        'color': c.color,
        'kind': c.kind.id,
      };

  Transaction _transactionFromRow(dynamic raw) {
    final row = raw as Map<String, dynamic>;
    return Transaction(
      id: row['id'] as String,
      accountId: row['account_id'] as String,
      categoryId: row['category_id'] as String,
      amount: (row['amount'] as num).toDouble(),
      date: row['date'] as String,
      merchant: row['merchant'] as String,
      note: row['note'] as String?,
      paymentType: PaymentTypeX.fromId(row['payment_type'] as String? ?? 'card'),
      recurring: row['recurring'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _transactionToRow(Transaction t) => {
        'id': _ensureUuid(t.id),
        'user_id': _userId,
        'account_id': _ensureUuid(t.accountId),
        'category_id': _ensureUuid(t.categoryId),
        'amount': t.amount,
        'date': t.date,
        'merchant': t.merchant,
        'note': t.note,
        'payment_type': t.paymentType.id,
        'recurring': t.recurring,
      };

  Budget _budgetFromRow(dynamic raw) {
    final row = raw as Map<String, dynamic>;
    return Budget(
      id: row['id'] as String,
      categoryId: row['category_id'] as String,
      monthlyLimit: (row['monthly_limit'] as num).toDouble(),
    );
  }

  Map<String, dynamic> _budgetToRow(Budget b) => {
        'id': _ensureUuid(b.id),
        'user_id': _userId,
        'category_id': _ensureUuid(b.categoryId),
        'monthly_limit': b.monthlyLimit,
      };

  Goal _goalFromRow(dynamic raw) {
    final row = raw as Map<String, dynamic>;
    return Goal(
      id: row['id'] as String,
      title: row['title'] as String,
      targetAmount: (row['target_amount'] as num).toDouble(),
      savedAmount: (row['saved_amount'] as num).toDouble(),
      targetDate: row['target_date'] as String,
      icon: row['icon'] as String? ?? 'shield',
      color: row['color'] as String? ?? '#7DE4D1',
    );
  }

  Map<String, dynamic> _goalToRow(Goal g) => {
        'id': _ensureUuid(g.id),
        'user_id': _userId,
        'title': g.title,
        'target_amount': g.targetAmount,
        'saved_amount': g.savedAmount,
        'target_date': g.targetDate,
        'icon': g.icon,
        'color': g.color,
      };
}
