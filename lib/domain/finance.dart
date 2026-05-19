import 'package:intl/intl.dart';

import 'models.dart';

bool _monthMatches(String date, String month) => date.startsWith('$month-');

String formatMoney(double value, [CurrencyCode currency = CurrencyCode.usd]) {
  final symbol = switch (currency) {
        CurrencyCode.usd => '\$',
        CurrencyCode.eur => '€',
        CurrencyCode.gbp => '£',
        CurrencyCode.idr => 'Rp ',
      };
  return NumberFormat.currency(symbol: symbol, decimalDigits: 0).format(value);
}

List<Transaction> transactionsForMonth(List<Transaction> all, String month) =>
    all.where((t) => _monthMatches(t.date, month)).toList();

DashboardSummary calculateDashboardSummary(DuetData data, String month) {
  final byId = {for (final c in data.categories) c.id: c};
  final monthly = transactionsForMonth(data.transactions, month);

  final income = monthly.fold<double>(0, (total, t) {
    final cat = byId[t.categoryId];
    return cat?.kind == CategoryKind.income ? total + t.amount : total;
  });
  final spent = monthly.fold<double>(0, (total, t) {
    final cat = byId[t.categoryId];
    return cat?.kind == CategoryKind.expense ? total + t.amount : total;
  });
  final balance = data.accounts.fold<double>(0, (total, a) => total + a.balance);
  final saved = data.goals.fold<double>(0, (total, g) => total + g.savedAmount);
  final target = data.goals.fold<double>(0, (total, g) => total + g.targetAmount);

  return DashboardSummary(
    balance: balance,
    income: income,
    spent: spent,
    transactionCount: monthly.length,
    savingsProgress: target == 0 ? 0 : ((saved / target) * 100).round(),
  );
}

List<BudgetProgress> calculateBudgetProgress(DuetData data, String month) {
  final byId = {for (final c in data.categories) c.id: c};
  final monthly = transactionsForMonth(data.transactions, month);

  return data.budgets.map((budget) {
    final category = byId[budget.categoryId];
    final spent = monthly
        .where((t) => t.categoryId == budget.categoryId)
        .fold<double>(0, (total, t) => total + t.amount);
    final percent = budget.monthlyLimit == 0 ? 0 : ((spent / budget.monthlyLimit) * 100).round();
    final BudgetStatus status = percent > 100
        ? BudgetStatus.over
        : percent >= 85
            ? BudgetStatus.near
            : BudgetStatus.healthy;
    return BudgetProgress(
      budgetId: budget.id,
      categoryId: budget.categoryId,
      categoryName: category?.name ?? 'Unknown',
      icon: category?.icon ?? 'circle',
      color: category?.color ?? '#F2F3F5',
      spent: spent,
      monthlyLimit: budget.monthlyLimit,
      percentUsed: percent,
      status: status,
    );
  }).toList();
}

List<Insight> createDuetInsights(DuetData data, String month, [DateTime? now]) {
  final reference = now ?? DateTime.now().toUtc();
  final progress = calculateBudgetProgress(data, month);
  final monthly = transactionsForMonth(data.transactions, month);
  final sortedMonthly = [...monthly]..sort((a, b) => b.date.compareTo(a.date));
  final latest = sortedMonthly.isEmpty ? null : sortedMonthly.first;
  final insights = <Insight>[];

  final healthyList = progress.where((p) => p.status == BudgetStatus.healthy).toList()
    ..sort((a, b) => a.percentUsed.compareTo(b.percentUsed));
  if (healthyList.isNotEmpty) {
    final h = healthyList.first;
    insights.add(Insight(
      id: 'insight_under_${h.categoryId}',
      kind: InsightKind.underBudget,
      severity: InsightSeverity.positive,
      linkedEntityId: h.categoryId,
      message: 'Duet noticed ${h.categoryName} is only ${h.percentUsed}% used. Sweet pace.',
    ));
  }

  final nearLimit = progress.firstWhere(
    (p) => p.status == BudgetStatus.near || p.status == BudgetStatus.over,
    orElse: () => const BudgetProgress(
      budgetId: '',
      categoryId: '',
      categoryName: '',
      icon: '',
      color: '',
      spent: 0,
      monthlyLimit: 0,
      percentUsed: 0,
      status: BudgetStatus.healthy,
    ),
  );
  if (nearLimit.budgetId.isNotEmpty) {
    insights.add(Insight(
      id: 'insight_near_${nearLimit.categoryId}',
      kind: InsightKind.nearLimit,
      severity:
          nearLimit.status == BudgetStatus.over ? InsightSeverity.warning : InsightSeverity.gentle,
      linkedEntityId: nearLimit.categoryId,
      message:
          '${nearLimit.categoryName} is at ${nearLimit.percentUsed}%. Duet can help you soften the rest of the month.',
    ));
  }

  if (latest != null) {
    final daysSince =
        reference.difference(DateTime.parse('${latest.date}T00:00:00Z')).inDays;
    if (daysSince >= 3) {
      insights.add(Insight(
        id: 'insight_no_recent_logs',
        kind: InsightKind.noRecentLogs,
        severity: InsightSeverity.gentle,
        message: 'Duet has not seen a new log in $daysSince days. A tiny check-in keeps the habit warm.',
      ));
    }
  }

  final goalCandidate = data.goals.firstWhere(
    (g) => g.targetAmount > 0 && g.savedAmount / g.targetAmount >= 0.5,
    orElse: () =>
        const Goal(id: '', title: '', targetAmount: 0, savedAmount: 0, targetDate: '', icon: '', color: ''),
  );
  if (goalCandidate.id.isNotEmpty) {
    final pct = ((goalCandidate.savedAmount / goalCandidate.targetAmount) * 100).round();
    insights.add(Insight(
      id: 'insight_goal_${goalCandidate.id}',
      kind: InsightKind.goalProgress,
      severity: InsightSeverity.positive,
      linkedEntityId: goalCandidate.id,
      message: '${goalCandidate.title} is $pct% funded. Duet is cheering quietly.',
    ));
  }

  final summary = calculateDashboardSummary(data, month);
  if (summary.income > 0 && summary.spent < summary.income * 0.55) {
    insights.add(const Insight(
      id: 'insight_spending_drop',
      kind: InsightKind.spendingDrop,
      severity: InsightSeverity.positive,
      message: 'Duet sees spending below your income rhythm this month. That gives your goals more room.',
    ));
  }

  return insights.take(4).toList();
}

DuetState hydrateDuetState(DuetData data, {String month = '2026-03', DateTime? now}) =>
    DuetState(
      data: data,
      month: month,
      summary: calculateDashboardSummary(data, month),
      budgets: calculateBudgetProgress(data, month),
      insights: createDuetInsights(data, month, now),
    );
