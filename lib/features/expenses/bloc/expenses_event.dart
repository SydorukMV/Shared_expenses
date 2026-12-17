part of 'expenses_bloc.dart';

sealed class ExpensesEvent {
  const ExpensesEvent();
}

final class ExpensesSubscriptionRequested extends ExpensesEvent {
  const ExpensesSubscriptionRequested(this.userId);

  final String userId;
}

final class ExpensesQueryChanged extends ExpensesEvent {
  const ExpensesQueryChanged(this.query);

  final String query;
}

final class ExpensesFilterChanged extends ExpensesEvent {
  const ExpensesFilterChanged(this.filter);

  final ExpenseFilter filter;
}

final class ExpenseSaved extends ExpensesEvent {
  const ExpenseSaved(this.expense);

  final Expense expense;
}

final class ExpenseDeleted extends ExpensesEvent {
  const ExpenseDeleted(this.expense);

  final Expense expense;
}

final class ExpenseRestored extends ExpensesEvent {
  const ExpenseRestored(this.expense);

  final Expense expense;
}
