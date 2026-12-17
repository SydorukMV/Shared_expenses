import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/unique_id.dart';
import '../../../data/models/expense.dart';
import '../../../data/models/expense_group.dart';
import '../../../data/models/settlement.dart';
import '../../../data/repositories/data_failure.dart';
import '../../../data/repositories/groups_repository.dart';
import '../../../domain/group_summary.dart';

part 'groups_event.dart';
part 'groups_state.dart';

class GroupsBloc extends Bloc<GroupsEvent, GroupsState> {
  GroupsBloc({required GroupsRepository groupsRepository})
    : _groupsRepository = groupsRepository,
      super(const GroupsState()) {
    on<GroupsSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<GroupDebtSettled>(_onDebtSettled);
  }

  final GroupsRepository _groupsRepository;
  List<ExpenseGroup>? _groups;
  List<Expense>? _expenses;

  Future<void> _onSubscriptionRequested(
    GroupsSubscriptionRequested event,
    Emitter<GroupsState> emit,
  ) async {
    _groups = null;
    _expenses = null;
    emit(
      GroupsState(status: GroupsStatus.loading, currentUserId: event.userId),
    );
    await Future.wait([
      emit.forEach(
        _groupsRepository.watchGroups(event.userId),
        onData: (groups) {
          _groups = groups;
          return _buildState();
        },
        onError: _failureState,
      ),
      emit.forEach(
        _groupsRepository.watchExpenses(event.userId),
        onData: (expenses) {
          _expenses = expenses;
          return _buildState();
        },
        onError: _failureState,
      ),
    ]);
  }

  GroupsState _buildState() {
    final groups = _groups;
    final expenses = _expenses;
    if (groups == null || expenses == null) return state;
    return state.copyWith(
      status: GroupsStatus.success,
      summaries: [
        for (final group in groups) GroupSummary.calculate(group, expenses),
      ],
    );
  }

  GroupsState _failureState(Object error, StackTrace stackTrace) {
    return state.copyWith(
      status: GroupsStatus.failure,
      message: error is DataFailure ? error.message : null,
    );
  }

  Future<void> _onDebtSettled(
    GroupDebtSettled event,
    Emitter<GroupsState> emit,
  ) async {
    try {
      await _groupsRepository.addSettlement(
        event.groupId,
        Settlement(
          id: createUniqueId(),
          fromId: event.debt.from.id,
          toId: event.debt.to.id,
          amount: event.debt.amount,
          date: DateTime.now(),
          createdBy: state.currentUserId,
        ),
      );
    } on DataFailure catch (failure) {
      emit(state.copyWith(message: failure.message));
    }
  }
}
