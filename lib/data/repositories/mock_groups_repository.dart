import 'dart:async';

import '../mock_data.dart';
import '../models/app_user.dart';
import '../models/expense.dart';
import '../models/expense_group.dart';
import '../models/member.dart';
import '../models/settlement.dart';
import 'auth_repository.dart';
import 'groups_repository.dart';

class MockGroupsRepository implements GroupsRepository {
  MockGroupsRepository({
    required AuthRepository authRepository,
    this.latency = const Duration(milliseconds: 600),
  }) : _authRepository = authRepository {
    _userSubscription = authRepository.userChanges().listen(_onUserChanged);
  }

  final AuthRepository _authRepository;
  final Duration latency;
  final _groupsController = StreamController<List<ExpenseGroup>>.broadcast();
  final _expensesController = StreamController<List<Expense>>.broadcast();
  late final StreamSubscription<AppUser?> _userSubscription;

  String? _loadedForUid;
  Future<void>? _loading;
  List<ExpenseGroup> _groups = const [];
  List<Expense> _expenses = const [];

  @override
  Stream<List<ExpenseGroup>> watchGroups() async* {
    await _ensureLoaded();
    yield _groups;
    yield* _groupsController.stream;
  }

  @override
  Stream<List<Expense>> watchExpenses() async* {
    await _ensureLoaded();
    yield _expenses;
    yield* _expensesController.stream;
  }

  @override
  Future<void> saveGroup(ExpenseGroup group) async {
    final index = _groups.indexWhere((item) => item.id == group.id);
    _groups = index == -1
        ? [group, ..._groups]
        : [..._groups.take(index), group, ..._groups.skip(index + 1)];
    _groupsController.add(_groups);
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    _groups = _groups.where((group) => group.id != groupId).toList();
    _expenses = _expenses
        .where((expense) => expense.groupId != groupId)
        .toList();
    _groupsController.add(_groups);
    _expensesController.add(_expenses);
  }

  @override
  Future<void> addSettlement(String groupId, Settlement settlement) async {
    final group = _groups.where((item) => item.id == groupId).firstOrNull;
    if (group == null) return;
    await saveGroup(
      group.copyWith(settlements: [...group.settlements, settlement]),
    );
  }

  @override
  Future<void> saveExpense(Expense expense) async {
    final index = _expenses.indexWhere((item) => item.id == expense.id);
    _expenses = index == -1
        ? [expense, ..._expenses]
        : [..._expenses.take(index), expense, ..._expenses.skip(index + 1)];
    _expensesController.add(_expenses);
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    _expenses = _expenses.where((expense) => expense.id != expenseId).toList();
    _expensesController.add(_expenses);
  }

  Future<void> dispose() async {
    await _userSubscription.cancel();
    await _groupsController.close();
    await _expensesController.close();
  }

  Future<void> _ensureLoaded() {
    final uid = _authRepository.currentUser?.uid;
    if (_loading == null || _loadedForUid != uid) {
      _loadedForUid = uid;
      _loading = _load();
    }
    return _loading!;
  }

  Future<void> _load() async {
    await Future<void>.delayed(latency);
    final user = _authRepository.currentUser;
    if (user == null) {
      _groups = const [];
      _expenses = const [];
      return;
    }
    final data = MockData.seed(_memberFor(user));
    _groups = data.groups;
    _expenses = data.expenses;
  }

  void _onUserChanged(AppUser? user) {
    if (user == null || user.uid != _loadedForUid || _groups.isEmpty) return;
    final me = _memberFor(user);
    _groups = [
      for (final group in _groups)
        group.copyWith(
          members: [
            for (final member in group.members)
              member.id == me.id ? me : member,
          ],
        ),
    ];
    _groupsController.add(_groups);
  }

  static Member _memberFor(AppUser user) {
    return Member(id: user.uid, name: user.displayName, email: user.email);
  }
}
