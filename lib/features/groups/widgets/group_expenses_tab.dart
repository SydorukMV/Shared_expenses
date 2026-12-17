import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/expense.dart';
import '../../../domain/group_summary.dart';
import '../../expenses/widgets/expense_list_entries.dart';

class GroupExpensesTab extends StatelessWidget {
  const GroupExpensesTab({
    super.key,
    required this.summary,
    required this.currentUserId,
  });

  final GroupSummary summary;
  final String currentUserId;

  String _payerLabel(Expense expense) {
    if (expense.payerId == currentUserId) return 'Платник: ви';
    final payer = summary.group.memberById(expense.payerId);
    return 'Платник: ${payer?.firstName ?? 'колишній учасник'}';
  }

  @override
  Widget build(BuildContext context) {
    if (summary.expenses.isEmpty) {
      return const Center(
        child: EmptyState(
          icon: Icons.receipt_long,
          title: 'Витрат ще немає',
          message: 'Натисніть «Витрата», щоб додати першу витрату групи',
        ),
      );
    }

    final entries = buildExpenseEntries(summary.expenses);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 96),
      itemCount: entries.length,
      itemBuilder: (context, index) => switch (entries[index]) {
        DayHeaderEntry(:final day) => DayHeader(day: day),
        ExpenseEntry(:final expense) => ExpenseTile(
          expense: expense,
          subtitle: _payerLabel(expense),
          myShare: expense.shareOf(currentUserId),
          onTap: () =>
              Navigator.of(context)
                  .pushNamed(AppRoutes.expense, arguments: expense.id),
        ),
      },
    );
  }
}
