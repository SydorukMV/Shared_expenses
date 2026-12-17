import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/member.dart';
import '../models/expense_filter.dart';

class ExpenseFilterChips extends StatelessWidget {
  const ExpenseFilterChips({
    super.key,
    required this.filter,
    required this.members,
    required this.onChanged,
  });

  final ExpenseFilter filter;
  final List<Member> members;
  final ValueChanged<ExpenseFilter> onChanged;

  String _periodLabel(ExpensePeriod period) {
    final range = filter.customRange;
    if (period == ExpensePeriod.custom && range != null) {
      return '${formatShortDate(range.start)} – ${formatShortDate(range.end)}';
    }
    return period.chipLabel;
  }

  String _amountLabel() {
    final min = filter.minAmount;
    final max = filter.maxAmount;
    if (min != null && max != null) {
      return '${formatMoney(min)} – ${formatMoney(max)}';
    }
    return min != null ? 'від ${formatMoney(min)}' : 'до ${formatMoney(max!)}';
  }

  @override
  Widget build(BuildContext context) {
    final period = filter.period;
    final memberId = filter.memberId;
    final member = members.where((item) => item.id == memberId).firstOrNull;
    final categories = filter.categories;

    final chips = [
      if (period != null)
        (
          icon: Icons.date_range,
          label: _periodLabel(period),
          clear: () =>
              filter.copyWith(period: () => null, customRange: () => null),
        ),
      if (categories.isNotEmpty)
        (
          icon: Icons.category,
          label: categories.length == 1
              ? categories.first.label
              : 'Категорії: ${categories.length}',
          clear: () => filter.copyWith(categories: const {}),
        ),
      if (member != null)
        (
          icon: Icons.person,
          label: member.firstName,
          clear: () => filter.copyWith(memberId: () => null),
        ),
      if (filter.hasAmountRange)
        (
          icon: Icons.payments,
          label: _amountLabel(),
          clear: () =>
              filter.copyWith(minAmount: () => null, maxAmount: () => null),
        ),
      if (filter.sort != ExpenseSort.newest)
        (
          icon: Icons.sort,
          label: filter.sort.label,
          clear: () => filter.copyWith(sort: ExpenseSort.newest),
        ),
    ];

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          for (final chip in chips)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: InputChip(
                avatar: Icon(chip.icon, size: 18),
                label: Text(chip.label),
                selected: true,
                showCheckmark: false,
                onDeleted: () => onChanged(chip.clear()),
              ),
            ),
          ActionChip(
            label: const Text('Скинути все'),
            onPressed: () => onChanged(const ExpenseFilter()),
          ),
        ],
      ),
    );
  }
}
