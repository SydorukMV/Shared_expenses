part of 'expense_form_bloc.dart';

sealed class ExpenseFormEvent {
  const ExpenseFormEvent();
}

final class ExpenseCreateRequested extends ExpenseFormEvent {
  const ExpenseCreateRequested(this.expense);

  final Expense expense;
}

final class ExpenseUpdateRequested extends ExpenseFormEvent {
  const ExpenseUpdateRequested(this.expense);

  final Expense expense;
}
