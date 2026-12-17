import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/expense_group.dart';
import '../../../data/models/member.dart';
import '../../../data/repositories/data_failure.dart';
import '../../../data/repositories/groups_repository.dart';
import '../../../data/repositories/users_repository.dart';

part 'group_form_event.dart';
part 'group_form_state.dart';

class GroupFormBloc extends Bloc<GroupFormEvent, GroupFormState> {
  GroupFormBloc({
    required GroupsRepository groupsRepository,
    required UsersRepository usersRepository,
  }) : _groupsRepository = groupsRepository,
       _usersRepository = usersRepository,
       super(const GroupFormInitial()) {
    on<GroupCreateRequested>(_onCreateRequested, transformer: droppable());
    on<GroupUpdateRequested>(_onUpdateRequested, transformer: droppable());
    on<GroupDeleteRequested>(_onDeleteRequested, transformer: droppable());
  }

  final GroupsRepository _groupsRepository;
  final UsersRepository _usersRepository;

  Future<void> _onCreateRequested(
    GroupCreateRequested event,
    Emitter<GroupFormState> emit,
  ) async {
    emit(const GroupFormSubmitting(GroupFormAction.create));
    try {
      final group = event.group.copyWith(
        members: await _linkMembers(event.group.members, known: const {}),
      );
      await _groupsRepository.saveGroup(group);
      emit(GroupFormSuccess(GroupFormAction.create, group));
    } on DataFailure catch (failure) {
      emit(GroupFormFailure(GroupFormAction.create, failure.message));
    }
  }

  Future<void> _onUpdateRequested(
    GroupUpdateRequested event,
    Emitter<GroupFormState> emit,
  ) async {
    emit(const GroupFormSubmitting(GroupFormAction.update));
    try {
      final group = event.group.copyWith(
        members: await _linkMembers(
          event.group.members,
          known: event.original.memberIds.toSet(),
        ),
      );
      await _groupsRepository.saveGroup(group);
      emit(GroupFormSuccess(GroupFormAction.update, group));
    } on DataFailure catch (failure) {
      emit(GroupFormFailure(GroupFormAction.update, failure.message));
    }
  }

  Future<void> _onDeleteRequested(
    GroupDeleteRequested event,
    Emitter<GroupFormState> emit,
  ) async {
    emit(const GroupFormSubmitting(GroupFormAction.delete));
    try {
      await _groupsRepository.deleteGroup(event.group.id);
      emit(GroupFormSuccess(GroupFormAction.delete, event.group));
    } on DataFailure catch (failure) {
      emit(GroupFormFailure(GroupFormAction.delete, failure.message));
    }
  }

  Future<List<Member>> _linkMembers(
    List<Member> members, {
    required Set<String> known,
  }) async {
    final linked = <Member>[];
    for (final member in members) {
      final candidate = known.contains(member.id)
          ? member
          : await _usersRepository.linkMember(member);
      final isDuplicate = linked.any((item) => item.id == candidate.id);
      if (!isDuplicate) linked.add(candidate);
    }
    return linked;
  }
}
