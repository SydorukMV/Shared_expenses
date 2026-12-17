part of 'groups_bloc.dart';

sealed class GroupsEvent {
  const GroupsEvent();
}

final class GroupsSubscriptionRequested extends GroupsEvent {
  const GroupsSubscriptionRequested(this.userId);

  final String userId;
}

final class GroupDebtSettled extends GroupsEvent {
  const GroupDebtSettled({required this.groupId, required this.debt});

  final String groupId;
  final Debt debt;
}
