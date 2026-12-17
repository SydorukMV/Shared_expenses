part of 'group_form_bloc.dart';

sealed class GroupFormEvent {
  const GroupFormEvent();
}

final class GroupCreateRequested extends GroupFormEvent {
  const GroupCreateRequested(this.group);

  final ExpenseGroup group;
}

final class GroupUpdateRequested extends GroupFormEvent {
  const GroupUpdateRequested({required this.group, required this.original});

  final ExpenseGroup group;
  final ExpenseGroup original;
}

final class GroupDeleteRequested extends GroupFormEvent {
  const GroupDeleteRequested(this.group);

  final ExpenseGroup group;
}
