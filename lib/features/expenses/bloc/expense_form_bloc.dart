import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/expense.dart';
import '../../../data/repositories/data_failure.dart';
import '../../../data/repositories/groups_repository.dart';

part 'expense_form_event.dart';
part 'expense_form_state.dart';

class ExpenseFormBloc extends Bloc<ExpenseFormEvent, ExpenseFormState> {
  ExpenseFormBloc({required GroupsRepository groupsRepository})
    : _groupsRepository = groupsRepository,
      super(const ExpenseFormInitial()) {
    on<ExpenseCreateRequested>(_onCreateRequested, transformer: droppable());
    on<ExpenseUpdateRequested>(_onUpdateRequested, transformer: droppable());
  }

  final GroupsRepository _groupsRepository;

  Future<void> _onCreateRequested(
    ExpenseCreateRequested event,
    Emitter<ExpenseFormState> emit,
  ) {
    return _save(event.expense, ExpenseFormAction.create, emit);
  }

  Future<void> _onUpdateRequested(
    ExpenseUpdateRequested event,
    Emitter<ExpenseFormState> emit,
  ) {
    return _save(event.expense, ExpenseFormAction.update, emit);
  }

  Future<void> _save(
    Expense expense,
    ExpenseFormAction action,
    Emitter<ExpenseFormState> emit,
  ) async {
    emit(ExpenseFormSubmitting(action));
    try {
      await _groupsRepository.saveExpense(expense);
      emit(ExpenseFormSuccess(action, expense));
    } on DataFailure catch (failure) {
      emit(ExpenseFormFailure(action, failure.message));
    }
  }
}
