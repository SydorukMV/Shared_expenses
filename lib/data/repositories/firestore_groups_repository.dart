import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/expense.dart';
import '../models/expense_group.dart';
import '../models/member.dart';
import '../models/settlement.dart';
import 'data_failure.dart';
import 'groups_repository.dart';

class FirestoreGroupsRepository implements GroupsRepository {
  FirestoreGroupsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _localWriteTimeout = Duration(seconds: 4);

  final FirebaseFirestore _firestore;

  CollectionReference<ExpenseGroup> get _groups => _firestore
      .collection('groups')
      .withConverter(
        fromFirestore: ExpenseGroup.fromFirestore,
        toFirestore: (group, _) => group.toFirestore(),
      );

  CollectionReference<Expense> _expenses(String groupId) => _firestore
      .collection('groups')
      .doc(groupId)
      .collection('expenses')
      .withConverter(
        fromFirestore: Expense.fromFirestore,
        toFirestore: (expense, _) => expense.toFirestore(),
      );

  CollectionReference<Settlement> _settlements(String groupId) => _firestore
      .collection('groups')
      .doc(groupId)
      .collection('settlements')
      .withConverter(
        fromFirestore: Settlement.fromFirestore,
        toFirestore: (settlement, _) => settlement.toFirestore(),
      );

  Query<ExpenseGroup> _groupsOf(String userId) =>
      _groups.where('memberIds', arrayContains: userId);

  @override
  Stream<List<ExpenseGroup>> watchGroups(String userId) {
    return _joinGroupChildren(
      _groupsOf(userId),
      childQuery: (groupId) => _settlements(groupId).orderBy('date'),
      combine: (groups, settlements) => [
        for (final group in groups)
          group.copyWith(settlements: settlements[group.id]),
      ],
    );
  }

  @override
  Stream<List<Expense>> watchExpenses(String userId) {
    return _joinGroupChildren(
      _groupsOf(userId),
      childQuery: (groupId) =>
          _expenses(groupId).orderBy('date', descending: true),
      combine: (groups, expenses) =>
          [for (final group in groups) ...?expenses[group.id]]
            ..sort((a, b) => b.date.compareTo(a.date)),
    );
  }

  @override
  Future<void> saveGroup(ExpenseGroup group) {
    return _commit(_groups.doc(group.id).set(group));
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    try {
      final expenses = await _expenses(groupId).get();
      final settlements = await _settlements(groupId).get();
      final batch = _firestore.batch();
      for (final doc in expenses.docs) {
        batch.delete(doc.reference);
      }
      for (final doc in settlements.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_groups.doc(groupId));
      await _commit(batch.commit());
    } on FirebaseException catch (error) {
      throw DataFailure.fromFirebase(error);
    }
  }

  @override
  Future<void> addSettlement(String groupId, Settlement settlement) {
    return _commit(_settlements(groupId).doc(settlement.id).set(settlement));
  }

  @override
  Future<void> saveExpense(Expense expense) {
    return _commit(_expenses(expense.groupId).doc(expense.id).set(expense));
  }

  @override
  Future<void> deleteExpense(Expense expense) {
    return _commit(_expenses(expense.groupId).doc(expense.id).delete());
  }

  @override
  Future<void> updateMemberProfile(AppUser user) async {
    final updated = Member(
      id: user.uid,
      name: user.displayName,
      email: user.email,
      photoUrl: user.photoUrl,
    );
    try {
      final snapshot = await _groupsOf(user.uid).get();
      final batch = _firestore.batch();
      var hasChanges = false;
      for (final doc in snapshot.docs) {
        final group = doc.data();
        final current = group.memberById(user.uid);
        if (current == null || current == updated) continue;
        batch.update(doc.reference, {
          'members': [
            for (final member in group.members)
              (member.id == user.uid ? updated : member).toMap(),
          ],
        });
        hasChanges = true;
      }
      if (hasChanges) await _commit(batch.commit());
    } on FirebaseException catch (error) {
      throw DataFailure.fromFirebase(error);
    }
  }

  Future<void> _commit(Future<void> write) async {
    try {
      await write.timeout(_localWriteTimeout);
    } on TimeoutException {
      return;
    } on FirebaseException catch (error) {
      throw DataFailure.fromFirebase(error);
    }
  }

  Stream<List<R>> _joinGroupChildren<C, R>(
    Query<ExpenseGroup> groupsQuery, {
    required Query<C> Function(String groupId) childQuery,
    required List<R> Function(
      List<ExpenseGroup> groups,
      Map<String, List<C>> children,
    )
    combine,
  }) {
    late final StreamController<List<R>> controller;
    StreamSubscription<QuerySnapshot<ExpenseGroup>>? groupsSubscription;
    final childSubscriptions = <String, StreamSubscription<QuerySnapshot<C>>>{};
    final children = <String, List<C>>{};
    List<ExpenseGroup>? groups;

    void emitIfReady() {
      final current = groups;
      if (current == null) return;
      if (current.any((group) => !children.containsKey(group.id))) return;
      controller.add(combine(current, children));
    }

    void onGroups(QuerySnapshot<ExpenseGroup> snapshot) {
      final current = [for (final doc in snapshot.docs) doc.data()]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      groups = current;
      final ids = {for (final group in current) group.id};

      for (final id in childSubscriptions.keys.toList()) {
        if (ids.contains(id)) continue;
        childSubscriptions.remove(id)?.cancel();
        children.remove(id);
      }
      for (final id in ids) {
        childSubscriptions[id] ??= childQuery(id).snapshots().listen(
          (snapshot) {
            children[id] = [for (final doc in snapshot.docs) doc.data()];
            emitIfReady();
          },
          onError: (Object _) {
            children[id] = const [];
            emitIfReady();
          },
        );
      }
      emitIfReady();
    }

    controller = StreamController<List<R>>(
      onListen: () {
        groupsSubscription = groupsQuery.snapshots().listen(
          onGroups,
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(
              error is FirebaseException
                  ? DataFailure.fromFirebase(error)
                  : error,
              stackTrace,
            );
          },
        );
      },
      onCancel: () async {
        await groupsSubscription?.cancel();
        await Future.wait([
          for (final subscription in childSubscriptions.values)
            subscription.cancel(),
        ]);
        childSubscriptions.clear();
      },
    );
    return controller.stream;
  }
}
