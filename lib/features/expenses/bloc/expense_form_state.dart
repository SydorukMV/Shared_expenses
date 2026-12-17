part of 'expense_form_bloc.dart';

enum ExpenseFormAction { create, update }

sealed class ExpenseFormState extends Equatable {
  const ExpenseFormState();

  bool get isSubmitting => this is ExpenseFormSubmitting;

  @override
  List<Object?> get props => [];
}

final class ExpenseFormInitial extends ExpenseFormState {
  const ExpenseFormInitial();
}

final class ExpenseFormSubmitting extends ExpenseFormState {
  const ExpenseFormSubmitting(this.action);

  final ExpenseFormAction action;

  @override
  List<Object?> get props => [action];
}

final class ExpenseFormSuccess extends ExpenseFormState {
  const ExpenseFormSuccess(this.action, this.expense);

  final ExpenseFormAction action;
  final Expense expense;

  @override
  List<Object?> get props => [action, expense];
}

final class ExpenseFormFailure extends ExpenseFormState {
  const ExpenseFormFailure(this.action, this.message);

  final ExpenseFormAction action;
  final String message;

  @override
  List<Object?> get props => [action, message];
}
