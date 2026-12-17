import '../models/expense.dart';
import '../models/expense_group.dart';
import '../models/settlement.dart';

abstract interface class GroupsRepository {
  Stream<List<ExpenseGroup>> watchGroups();

  Stream<List<Expense>> watchExpenses();

  Future<void> saveGroup(ExpenseGroup group);

  Future<void> deleteGroup(String groupId);

  Future<void> addSettlement(String groupId, Settlement settlement);

  Future<void> saveExpense(Expense expense);

  Future<void> deleteExpense(String expenseId);
}
