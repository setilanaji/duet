import 'package:flutter_test/flutter_test.dart';

import 'package:duet/domain/finance.dart';
import 'package:duet/domain/seed.dart';

void main() {
  test('dashboard summary matches seed for 2026-03', () {
    final summary = calculateDashboardSummary(duetSeedData, '2026-03');
    expect(summary.balance, 2140 + 5820 + 982);
    expect(summary.income, 6800 + 1629);
    expect(summary.spent, 219 + 270 + 245 + 82 + 2380 + 425);
    expect(summary.transactionCount, 8);
  });

  test('budget progress flags Home as near or over', () {
    final progress = calculateBudgetProgress(duetSeedData, '2026-03');
    final home = progress.firstWhere((b) => b.categoryId == 'cat_home');
    expect(home.percentUsed, greaterThanOrEqualTo(85));
  });
}
