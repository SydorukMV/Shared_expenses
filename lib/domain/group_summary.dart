import 'dart:math';

import '../data/models/expense.dart';
import '../data/models/expense_group.dart';
import '../data/models/member.dart';

class MemberBalance {
  const MemberBalance({
    required this.member,
    required this.paid,
    required this.share,
    required this.balance,
  });

  final Member member;
  final int paid;
  final int share;
  final int balance;
}

class Debt {
  const Debt({required this.from, required this.to, required this.amount});

  final Member from;
  final Member to;
  final int amount;
}

class GroupSummary {
  const GroupSummary._({
    required this.group,
    required this.expenses,
    required this.total,
    required this.balances,
    required this.debts,
    required this.pairwiseTransfers,
  });

  factory GroupSummary.calculate(
    ExpenseGroup group,
    Iterable<Expense> allExpenses,
  ) {
    final expenses =
        allExpenses.where((expense) => expense.groupId == group.id).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final paid = <String, int>{};
    final share = <String, int>{};
    final settled = <String, int>{};
    final pairwise = <(String, String), int>{};

    void addDebt(String debtorId, String creditorId, int amount) {
      if (debtorId == creditorId || amount == 0) return;
      final ordered = debtorId.compareTo(creditorId) < 0;
      final key = ordered ? (debtorId, creditorId) : (creditorId, debtorId);
      pairwise[key] = (pairwise[key] ?? 0) + (ordered ? amount : -amount);
    }

    for (final expense in expenses) {
      paid[expense.payerId] = (paid[expense.payerId] ?? 0) + expense.amount;
      for (final MapEntry(key: memberId, value: amount)
          in expense.shares.entries) {
        share[memberId] = (share[memberId] ?? 0) + amount;
        addDebt(memberId, expense.payerId, amount);
      }
    }
    for (final settlement in group.settlements) {
      settled[settlement.fromId] =
          (settled[settlement.fromId] ?? 0) + settlement.amount;
      settled[settlement.toId] =
          (settled[settlement.toId] ?? 0) - settlement.amount;
      addDebt(settlement.toId, settlement.fromId, settlement.amount);
    }

    final balances = [
      for (final member in group.members)
        MemberBalance(
          member: member,
          paid: paid[member.id] ?? 0,
          share: share[member.id] ?? 0,
          balance:
              (paid[member.id] ?? 0) -
              (share[member.id] ?? 0) +
              (settled[member.id] ?? 0),
        ),
    ];

    return GroupSummary._(
      group: group,
      expenses: expenses,
      total: expenses.fold(0, (sum, expense) => sum + expense.amount),
      balances: balances,
      debts: _minimizeTransfers(balances),
      pairwiseTransfers: pairwise.values.where((amount) => amount != 0).length,
    );
  }

  final ExpenseGroup group;
  final List<Expense> expenses;
  final int total;
  final List<MemberBalance> balances;
  final List<Debt> debts;
  final int pairwiseTransfers;

  int balanceOf(String memberId) {
    for (final balance in balances) {
      if (balance.member.id == memberId) return balance.balance;
    }
    return 0;
  }

  Expense? expenseById(String expenseId) {
    for (final expense in expenses) {
      if (expense.id == expenseId) return expense;
    }
    return null;
  }

  bool isMemberInvolved(String memberId) {
    return expenses.any((expense) => expense.involves(memberId)) ||
        group.settlements.any(
          (settlement) =>
              settlement.fromId == memberId || settlement.toId == memberId,
        );
  }

  static List<Debt> _minimizeTransfers(List<MemberBalance> balances) {
    final debtors = [
      for (final item in balances)
        if (item.balance < 0) (member: item.member, amount: -item.balance),
    ];
    final creditors = [
      for (final item in balances)
        if (item.balance > 0) (member: item.member, amount: item.balance),
    ];
    final debts = <Debt>[];

    while (debtors.isNotEmpty && creditors.isNotEmpty) {
      debtors.sort((a, b) => b.amount.compareTo(a.amount));
      creditors.sort((a, b) => b.amount.compareTo(a.amount));
      final debtor = debtors.first;
      final creditor = creditors.first;
      final amount = min(debtor.amount, creditor.amount);
      debts.add(Debt(from: debtor.member, to: creditor.member, amount: amount));

      debtors[0] = (member: debtor.member, amount: debtor.amount - amount);
      creditors[0] = (
        member: creditor.member,
        amount: creditor.amount - amount,
      );
      debtors.removeWhere((item) => item.amount == 0);
      creditors.removeWhere((item) => item.amount == 0);
    }
    return debts;
  }
}
