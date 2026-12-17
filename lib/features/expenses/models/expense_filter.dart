import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../data/models/expense.dart';
import '../../../data/models/expense_category.dart';

enum ExpensePeriod {
  week('Тиждень', 'Останні 7 днів', 7),
  month('Місяць', 'Останні 30 днів', 30),
  custom('Свій період', 'Свій період', 0);

  const ExpensePeriod(this.label, this.chipLabel, this.days);

  final String label;
  final String chipLabel;
  final int days;
}

enum ExpenseSort {
  newest('Спочатку нові'),
  oldest('Спочатку старі'),
  largest('Спочатку більші суми');

  const ExpenseSort(this.label);

  final String label;

  bool get groupsByDay => this != ExpenseSort.largest;

  int compare(Expense a, Expense b) => switch (this) {
    ExpenseSort.newest => b.date.compareTo(a.date),
    ExpenseSort.oldest => a.date.compareTo(b.date),
    ExpenseSort.largest => b.amount.compareTo(a.amount),
  };
}

class ExpenseFilter extends Equatable {
  const ExpenseFilter({
    this.period,
    this.customRange,
    this.categories = const {},
    this.memberId,
    this.minAmount,
    this.maxAmount,
    this.sort = ExpenseSort.newest,
  });

  final ExpensePeriod? period;
  final DateTimeRange? customRange;
  final Set<ExpenseCategory> categories;
  final String? memberId;
  final int? minAmount;
  final int? maxAmount;
  final ExpenseSort sort;

  bool get hasAmountRange => minAmount != null || maxAmount != null;

  int get activeCount => [
    period != null,
    categories.isNotEmpty,
    memberId != null,
    hasAmountRange,
    sort != ExpenseSort.newest,
  ].where((isActive) => isActive).length;

  DateTimeRange? dateRange(DateTime now) {
    final today = DateUtils.dateOnly(now);
    return switch (period) {
      null => null,
      ExpensePeriod.custom => customRange,
      final ExpensePeriod period => DateTimeRange(
        start: DateUtils.addDaysToDate(today, 1 - period.days),
        end: today,
      ),
    };
  }

  bool matches(Expense expense, DateTime now) {
    final range = dateRange(now);
    if (range != null) {
      final day = DateUtils.dateOnly(expense.date);
      if (day.isBefore(range.start) || day.isAfter(range.end)) return false;
    }
    if (categories.isNotEmpty && !categories.contains(expense.category)) {
      return false;
    }
    final memberId = this.memberId;
    if (memberId != null && !expense.involves(memberId)) return false;
    final minAmount = this.minAmount;
    if (minAmount != null && expense.amount < minAmount) return false;
    final maxAmount = this.maxAmount;
    if (maxAmount != null && expense.amount > maxAmount) return false;
    return true;
  }

  ExpenseFilter copyWith({
    ValueGetter<ExpensePeriod?>? period,
    ValueGetter<DateTimeRange?>? customRange,
    Set<ExpenseCategory>? categories,
    ValueGetter<String?>? memberId,
    ValueGetter<int?>? minAmount,
    ValueGetter<int?>? maxAmount,
    ExpenseSort? sort,
  }) {
    return ExpenseFilter(
      period: period == null ? this.period : period(),
      customRange: customRange == null ? this.customRange : customRange(),
      categories: categories ?? this.categories,
      memberId: memberId == null ? this.memberId : memberId(),
      minAmount: minAmount == null ? this.minAmount : minAmount(),
      maxAmount: maxAmount == null ? this.maxAmount : maxAmount(),
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props => [
    period,
    customRange,
    categories,
    memberId,
    minAmount,
    maxAmount,
    sort,
  ];
}
