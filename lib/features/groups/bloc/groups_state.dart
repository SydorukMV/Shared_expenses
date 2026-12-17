part of 'groups_bloc.dart';

enum GroupsStatus { initial, loading, success, failure }

final class GroupsState extends Equatable {
  const GroupsState({
    this.status = GroupsStatus.initial,
    this.currentUserId = '',
    this.summaries = const [],
    this.message,
  });

  final GroupsStatus status;
  final String currentUserId;
  final List<GroupSummary> summaries;
  final String? message;

  bool get isLoading =>
      status == GroupsStatus.initial || status == GroupsStatus.loading;

  int get owedToMe => summaries
      .map((summary) => summary.balanceOf(currentUserId))
      .where((balance) => balance > 0)
      .fold(0, (sum, balance) => sum + balance);

  int get iOwe => summaries
      .map((summary) => summary.balanceOf(currentUserId))
      .where((balance) => balance < 0)
      .fold(0, (sum, balance) => sum - balance);

  GroupSummary? summaryById(String groupId) {
    for (final summary in summaries) {
      if (summary.group.id == groupId) return summary;
    }
    return null;
  }

  ({GroupSummary summary, Expense expense})? findExpense(String expenseId) {
    for (final summary in summaries) {
      final expense = summary.expenseById(expenseId);
      if (expense != null) return (summary: summary, expense: expense);
    }
    return null;
  }

  GroupsState copyWith({
    GroupsStatus? status,
    List<GroupSummary>? summaries,
    String? message,
  }) {
    return GroupsState(
      status: status ?? this.status,
      currentUserId: currentUserId,
      summaries: summaries ?? this.summaries,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, currentUserId, summaries, message];
}
