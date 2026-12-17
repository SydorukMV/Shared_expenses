part of 'expenses_bloc.dart';

enum ExpensesStatus { initial, loading, success, failure }

final class ExpensesState extends Equatable {
  const ExpensesState({
    this.status = ExpensesStatus.initial,
    this.currentUserId = '',
    this.groups = const [],
    this.expenses = const [],
    this.query = '',
    this.filter = const ExpenseFilter(),
    this.message,
  });

  final ExpensesStatus status;
  final String currentUserId;
  final List<ExpenseGroup> groups;
  final List<Expense> expenses;
  final String query;
  final ExpenseFilter filter;
  final String? message;

  bool get isLoading =>
      status == ExpensesStatus.initial || status == ExpensesStatus.loading;

  List<Expense> get visibleExpenses {
    final now = DateTime.now();
    final query = this.query.trim().toLowerCase();
    return expenses
        .where(
          (expense) =>
              (query.isEmpty || expense.title.toLowerCase().contains(query)) &&
              filter.matches(expense, now),
        )
        .toList()
      ..sort(filter.sort.compare);
  }

  List<Expense> latestExpenses(int count) {
    return ([
      ...expenses,
    ]..sort(ExpenseSort.newest.compare)).take(count).toList();
  }

  List<Member> get members {
    final byId = <String, Member>{
      for (final group in groups)
        for (final member in group.members) member.id: member,
    };
    return byId.values.toList()..sort((a, b) {
      if (a.id == currentUserId) return -1;
      if (b.id == currentUserId) return 1;
      return a.name.compareTo(b.name);
    });
  }

  int get maxAmount => expenses.fold(
    0,
    (max, expense) => expense.amount > max ? expense.amount : max,
  );

  String groupName(String groupId) {
    for (final group in groups) {
      if (group.id == groupId) return group.name;
    }
    return '';
  }

  ExpensesState copyWith({
    ExpensesStatus? status,
    List<ExpenseGroup>? groups,
    List<Expense>? expenses,
    String? query,
    ExpenseFilter? filter,
    String? message,
  }) {
    return ExpensesState(
      status: status ?? this.status,
      currentUserId: currentUserId,
      groups: groups ?? this.groups,
      expenses: expenses ?? this.expenses,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentUserId,
    groups,
    expenses,
    query,
    filter,
    message,
  ];
}
