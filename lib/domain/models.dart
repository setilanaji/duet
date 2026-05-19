import 'package:equatable/equatable.dart';

enum CurrencyCode { usd, idr, eur, gbp }

extension CurrencyCodeX on CurrencyCode {
  String get code => switch (this) {
        CurrencyCode.usd => 'USD',
        CurrencyCode.idr => 'IDR',
        CurrencyCode.eur => 'EUR',
        CurrencyCode.gbp => 'GBP',
      };
  static CurrencyCode fromCode(String value) =>
      CurrencyCode.values.firstWhere((c) => c.code == value.toUpperCase(),
          orElse: () => CurrencyCode.usd);
}

enum MascotPose { wave, heart, cheer, calm }

extension MascotPoseX on MascotPose {
  String get id => name;
  static MascotPose fromId(String value) =>
      MascotPose.values.firstWhere((p) => p.name == value, orElse: () => MascotPose.wave);
}

enum ThemeName { duetPink, bubble, mint, lilac, sunny }

extension ThemeNameX on ThemeName {
  String get id => switch (this) {
        ThemeName.duetPink => 'duet-pink',
        ThemeName.bubble => 'bubble',
        ThemeName.mint => 'mint',
        ThemeName.lilac => 'lilac',
        ThemeName.sunny => 'sunny',
      };
  static ThemeName fromId(String value) => switch (value) {
        'bubble' => ThemeName.bubble,
        'mint' => ThemeName.mint,
        'lilac' => ThemeName.lilac,
        'sunny' => ThemeName.sunny,
        _ => ThemeName.duetPink,
      };
}

enum AccountType { cash, card, bank, savings }

extension AccountTypeX on AccountType {
  String get id => name;
  static AccountType fromId(String value) =>
      AccountType.values.firstWhere((t) => t.name == value, orElse: () => AccountType.cash);
}

enum CategoryKind { income, expense }

extension CategoryKindX on CategoryKind {
  String get id => name;
  static CategoryKind fromId(String value) =>
      CategoryKind.values.firstWhere((k) => k.name == value, orElse: () => CategoryKind.expense);
}

enum PaymentType { cash, card, bank, wallet }

extension PaymentTypeX on PaymentType {
  String get id => name;
  static PaymentType fromId(String value) =>
      PaymentType.values.firstWhere((p) => p.name == value, orElse: () => PaymentType.card);
}

enum BudgetStatus { healthy, near, over }

enum InsightKind { underBudget, nearLimit, noRecentLogs, goalProgress, spendingDrop }

extension InsightKindX on InsightKind {
  String get label => switch (this) {
        InsightKind.underBudget => 'under-budget',
        InsightKind.nearLimit => 'near-limit',
        InsightKind.noRecentLogs => 'no-recent-logs',
        InsightKind.goalProgress => 'goal-progress',
        InsightKind.spendingDrop => 'spending-drop',
      };
}

enum InsightSeverity { positive, gentle, warning }

class Profile extends Equatable {
  final String id;
  final String displayName;
  final String email;
  final String avatarInitials;
  final CurrencyCode currency;
  final int monthStartDay;
  final ThemeName theme;
  final MascotPose mascotPose;
  final bool smartTipsEnabled;

  const Profile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.avatarInitials,
    required this.currency,
    required this.monthStartDay,
    required this.theme,
    required this.mascotPose,
    required this.smartTipsEnabled,
  });

  Profile copyWith({
    String? displayName,
    String? email,
    String? avatarInitials,
    CurrencyCode? currency,
    int? monthStartDay,
    ThemeName? theme,
    MascotPose? mascotPose,
    bool? smartTipsEnabled,
  }) =>
      Profile(
        id: id,
        displayName: displayName ?? this.displayName,
        email: email ?? this.email,
        avatarInitials: avatarInitials ?? this.avatarInitials,
        currency: currency ?? this.currency,
        monthStartDay: monthStartDay ?? this.monthStartDay,
        theme: theme ?? this.theme,
        mascotPose: mascotPose ?? this.mascotPose,
        smartTipsEnabled: smartTipsEnabled ?? this.smartTipsEnabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'email': email,
        'avatarInitials': avatarInitials,
        'currency': currency.code,
        'monthStartDay': monthStartDay,
        'theme': theme.id,
        'mascotPose': mascotPose.id,
        'smartTipsEnabled': smartTipsEnabled,
      };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        displayName: json['displayName'] as String,
        email: json['email'] as String,
        avatarInitials: json['avatarInitials'] as String? ?? 'DU',
        currency: CurrencyCodeX.fromCode(json['currency'] as String? ?? 'USD'),
        monthStartDay: (json['monthStartDay'] as num?)?.toInt() ?? 1,
        theme: ThemeNameX.fromId(json['theme'] as String? ?? 'duet-pink'),
        mascotPose: MascotPoseX.fromId(json['mascotPose'] as String? ?? 'wave'),
        smartTipsEnabled: json['smartTipsEnabled'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [
        id,
        displayName,
        email,
        avatarInitials,
        currency,
        monthStartDay,
        theme,
        mascotPose,
        smartTipsEnabled,
      ];
}

class Account extends Equatable {
  final String id;
  final String name;
  final AccountType type;
  final double balance;
  final String color;
  final String icon;
  final bool manualBalance;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.color,
    required this.icon,
    required this.manualBalance,
  });

  Account copyWith({String? name, AccountType? type, double? balance, String? color, String? icon, bool? manualBalance}) =>
      Account(
        id: id,
        name: name ?? this.name,
        type: type ?? this.type,
        balance: balance ?? this.balance,
        color: color ?? this.color,
        icon: icon ?? this.icon,
        manualBalance: manualBalance ?? this.manualBalance,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.id,
        'balance': balance,
        'color': color,
        'icon': icon,
        'manualBalance': manualBalance,
      };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json['id'] as String,
        name: json['name'] as String,
        type: AccountTypeX.fromId(json['type'] as String),
        balance: (json['balance'] as num).toDouble(),
        color: json['color'] as String,
        icon: json['icon'] as String,
        manualBalance: json['manualBalance'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [id, name, type, balance, color, icon, manualBalance];
}

class Category extends Equatable {
  final String id;
  final String name;
  final String icon;
  final String color;
  final CategoryKind kind;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.kind,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'kind': kind.id,
      };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        color: json['color'] as String,
        kind: CategoryKindX.fromId(json['kind'] as String),
      );

  @override
  List<Object?> get props => [id, name, icon, color, kind];
}

class Transaction extends Equatable {
  final String id;
  final String accountId;
  final String categoryId;
  final double amount;
  final String date; // YYYY-MM-DD
  final String merchant;
  final String? note;
  final PaymentType paymentType;
  final bool recurring;

  const Transaction({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.date,
    required this.merchant,
    this.note,
    required this.paymentType,
    this.recurring = false,
  });

  Transaction copyWith({
    String? accountId,
    String? categoryId,
    double? amount,
    String? date,
    String? merchant,
    String? note,
    PaymentType? paymentType,
    bool? recurring,
  }) =>
      Transaction(
        id: id,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        merchant: merchant ?? this.merchant,
        note: note ?? this.note,
        paymentType: paymentType ?? this.paymentType,
        recurring: recurring ?? this.recurring,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'categoryId': categoryId,
        'amount': amount,
        'date': date,
        'merchant': merchant,
        if (note != null) 'note': note,
        'paymentType': paymentType.id,
        'recurring': recurring,
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as String,
        accountId: json['accountId'] as String,
        categoryId: json['categoryId'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: json['date'] as String,
        merchant: json['merchant'] as String,
        note: json['note'] as String?,
        paymentType: PaymentTypeX.fromId(json['paymentType'] as String? ?? 'card'),
        recurring: json['recurring'] as bool? ?? false,
      );

  @override
  List<Object?> get props =>
      [id, accountId, categoryId, amount, date, merchant, note, paymentType, recurring];
}

class Budget extends Equatable {
  final String id;
  final String categoryId;
  final double monthlyLimit;

  const Budget({required this.id, required this.categoryId, required this.monthlyLimit});

  Budget copyWith({double? monthlyLimit}) =>
      Budget(id: id, categoryId: categoryId, monthlyLimit: monthlyLimit ?? this.monthlyLimit);

  Map<String, dynamic> toJson() => {'id': id, 'categoryId': categoryId, 'monthlyLimit': monthlyLimit};

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        id: json['id'] as String,
        categoryId: json['categoryId'] as String,
        monthlyLimit: (json['monthlyLimit'] as num).toDouble(),
      );

  @override
  List<Object?> get props => [id, categoryId, monthlyLimit];
}

class Goal extends Equatable {
  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final String targetDate;
  final String icon;
  final String color;

  const Goal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.targetDate,
    required this.icon,
    required this.color,
  });

  Goal copyWith({double? savedAmount, String? title, double? targetAmount, String? targetDate}) => Goal(
        id: id,
        title: title ?? this.title,
        targetAmount: targetAmount ?? this.targetAmount,
        savedAmount: savedAmount ?? this.savedAmount,
        targetDate: targetDate ?? this.targetDate,
        icon: icon,
        color: color,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'targetDate': targetDate,
        'icon': icon,
        'color': color,
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'] as String,
        title: json['title'] as String,
        targetAmount: (json['targetAmount'] as num).toDouble(),
        savedAmount: (json['savedAmount'] as num).toDouble(),
        targetDate: json['targetDate'] as String,
        icon: json['icon'] as String,
        color: json['color'] as String,
      );

  @override
  List<Object?> get props => [id, title, targetAmount, savedAmount, targetDate, icon, color];
}

class Insight extends Equatable {
  final String id;
  final InsightKind kind;
  final InsightSeverity severity;
  final String message;
  final String? linkedEntityId;

  const Insight({
    required this.id,
    required this.kind,
    required this.severity,
    required this.message,
    this.linkedEntityId,
  });

  @override
  List<Object?> get props => [id, kind, severity, message, linkedEntityId];
}

class DuetData extends Equatable {
  final Profile profile;
  final List<Account> accounts;
  final List<Category> categories;
  final List<Transaction> transactions;
  final List<Budget> budgets;
  final List<Goal> goals;

  const DuetData({
    required this.profile,
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.budgets,
    required this.goals,
  });

  DuetData copyWith({
    Profile? profile,
    List<Account>? accounts,
    List<Category>? categories,
    List<Transaction>? transactions,
    List<Budget>? budgets,
    List<Goal>? goals,
  }) =>
      DuetData(
        profile: profile ?? this.profile,
        accounts: accounts ?? this.accounts,
        categories: categories ?? this.categories,
        transactions: transactions ?? this.transactions,
        budgets: budgets ?? this.budgets,
        goals: goals ?? this.goals,
      );

  Map<String, dynamic> toJson() => {
        'profile': profile.toJson(),
        'accounts': accounts.map((a) => a.toJson()).toList(),
        'categories': categories.map((c) => c.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'budgets': budgets.map((b) => b.toJson()).toList(),
        'goals': goals.map((g) => g.toJson()).toList(),
      };

  factory DuetData.fromJson(Map<String, dynamic> json) => DuetData(
        profile: Profile.fromJson(json['profile'] as Map<String, dynamic>),
        accounts: (json['accounts'] as List).map((e) => Account.fromJson(e as Map<String, dynamic>)).toList(),
        categories:
            (json['categories'] as List).map((e) => Category.fromJson(e as Map<String, dynamic>)).toList(),
        transactions:
            (json['transactions'] as List).map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList(),
        budgets: (json['budgets'] as List).map((e) => Budget.fromJson(e as Map<String, dynamic>)).toList(),
        goals: (json['goals'] as List).map((e) => Goal.fromJson(e as Map<String, dynamic>)).toList(),
      );

  @override
  List<Object?> get props => [profile, accounts, categories, transactions, budgets, goals];
}

class DashboardSummary extends Equatable {
  final double balance;
  final double income;
  final double spent;
  final int transactionCount;
  final int savingsProgress;

  const DashboardSummary({
    required this.balance,
    required this.income,
    required this.spent,
    required this.transactionCount,
    required this.savingsProgress,
  });

  @override
  List<Object?> get props => [balance, income, spent, transactionCount, savingsProgress];
}

class BudgetProgress extends Equatable {
  final String budgetId;
  final String categoryId;
  final String categoryName;
  final String icon;
  final String color;
  final double spent;
  final double monthlyLimit;
  final int percentUsed;
  final BudgetStatus status;

  const BudgetProgress({
    required this.budgetId,
    required this.categoryId,
    required this.categoryName,
    required this.icon,
    required this.color,
    required this.spent,
    required this.monthlyLimit,
    required this.percentUsed,
    required this.status,
  });

  @override
  List<Object?> get props => [
        budgetId,
        categoryId,
        categoryName,
        icon,
        color,
        spent,
        monthlyLimit,
        percentUsed,
        status,
      ];
}

class DuetState extends Equatable {
  final DuetData data;
  final String month;
  final DashboardSummary summary;
  final List<BudgetProgress> budgets;
  final List<Insight> insights;

  const DuetState({
    required this.data,
    required this.month,
    required this.summary,
    required this.budgets,
    required this.insights,
  });

  @override
  List<Object?> get props => [data, month, summary, budgets, insights];
}
