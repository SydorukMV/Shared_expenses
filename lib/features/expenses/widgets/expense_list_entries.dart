import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/expense.dart';

sealed class ExpenseListEntry {
  const ExpenseListEntry();
}

final class DayHeaderEntry extends ExpenseListEntry {
  const DayHeaderEntry(this.day);

  final DateTime day;
}

final class ExpenseEntry extends ExpenseListEntry {
  const ExpenseEntry(this.expense);

  final Expense expense;
}

List<ExpenseListEntry> buildExpenseEntries(
  List<Expense> expenses, {
  bool groupByDay = true,
}) {
  final entries = <ExpenseListEntry>[];
  DateTime? currentDay;
  for (final expense in expenses) {
    final day = DateUtils.dateOnly(expense.date);
    if (groupByDay && day != currentDay) {
      entries.add(DayHeaderEntry(day));
      currentDay = day;
    }
    entries.add(ExpenseEntry(expense));
  }
  return entries;
}

class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Text(
        formatDayHeader(day),
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
