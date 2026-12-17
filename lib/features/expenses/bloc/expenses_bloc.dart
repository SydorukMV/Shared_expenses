import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/expense.dart';
import '../../../data/models/expense_group.dart';
import '../../../data/models/member.dart';
import '../../../data/repositories/groups_repository.dart';
import '../models/expense_filter.dart';

part 'expenses_event.dart';
part 'expenses_state.dart';

class ExpensesBloc extends Bloc<ExpensesEvent, ExpensesState> {
  ExpensesBloc({required GroupsRepository groupsRepository})
    : _groupsRepository = groupsRepository,
      super(const ExpensesState()) {
    on<ExpensesSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<ExpensesQueryChanged>(_onQueryChanged);
    on<ExpensesFilterChanged>(_onFilterChanged);
    on<ExpenseSaved>(_onExpenseSaved);
    on<ExpenseDeleted>(_onExpenseDeleted);
    on<ExpenseRestored>(_onExpenseRestored);
  }

  final GroupsRepository _groupsRepository;
  bool _groupsLoaded = false;
  bool _expensesLoaded = false;

  ExpensesStatus get _status => _groupsLoaded && _expensesLoaded
      ? ExpensesStatus.success
      : ExpensesStatus.loading;

  Future<void> _onSubscriptionRequested(
    ExpensesSubscriptionRequested event,
    Emitter<ExpensesState> emit,
  ) async {
    _groupsLoaded = false;
    _expensesLoaded = false;
    emit(
      ExpensesState(
        status: ExpensesStatus.loading,
        currentUserId: event.userId,
      ),
    );
    await Future.wait([
      emit.forEach(
        _groupsRepository.watchGroups(),
        onData: (groups) {
          _groupsLoaded = true;
          return state.copyWith(status: _status, groups: groups);
        },
        onError: (_, _) => state.copyWith(status: ExpensesStatus.failure),
      ),
      emit.forEach(
        _groupsRepository.watchExpenses(),
        onData: (expenses) {
          _expensesLoaded = true;
          return state.copyWith(status: _status, expenses: expenses);
        },
        onError: (_, _) => state.copyWith(status: ExpensesStatus.failure),
      ),
    ]);
  }

  void _onQueryChanged(
    ExpensesQueryChanged event,
    Emitter<ExpensesState> emit,
  ) {
    emit(state.copyWith(query: event.query));
  }

  void _onFilterChanged(
    ExpensesFilterChanged event,
    Emitter<ExpensesState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }

  Future<void> _onExpenseSaved(
    ExpenseSaved event,
    Emitter<ExpensesState> emit,
  ) {
    return _groupsRepository.saveExpense(event.expense);
  }

  Future<void> _onExpenseDeleted(
    ExpenseDeleted event,
    Emitter<ExpensesState> emit,
  ) {
    return _groupsRepository.deleteExpense(event.expense.id);
  }

  Future<void> _onExpenseRestored(
    ExpenseRestored event,
    Emitter<ExpensesState> emit,
  ) {
    return _groupsRepository.saveExpense(event.expense);
  }
}
