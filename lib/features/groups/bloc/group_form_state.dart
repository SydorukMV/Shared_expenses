part of 'group_form_bloc.dart';

enum GroupFormAction { create, update, delete }

sealed class GroupFormState extends Equatable {
  const GroupFormState();

  bool isSubmitting(GroupFormAction action) =>
      this is GroupFormSubmitting &&
      (this as GroupFormSubmitting).action == action;

  @override
  List<Object?> get props => [];
}

final class GroupFormInitial extends GroupFormState {
  const GroupFormInitial();
}

final class GroupFormSubmitting extends GroupFormState {
  const GroupFormSubmitting(this.action);

  final GroupFormAction action;

  @override
  List<Object?> get props => [action];
}

final class GroupFormSuccess extends GroupFormState {
  const GroupFormSuccess(this.action, this.group);

  final GroupFormAction action;
  final ExpenseGroup group;

  @override
  List<Object?> get props => [action, group];
}

final class GroupFormFailure extends GroupFormState {
  const GroupFormFailure(this.action, this.message);

  final GroupFormAction action;
  final String message;

  @override
  List<Object?> get props => [action, message];
}
