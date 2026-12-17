import 'package:equatable/equatable.dart';

import '../../domain/split_calculator.dart';
import 'expense_category.dart';
import 'split_method.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.payerId,
    required this.split,
    this.splitMethod = SplitMethod.equal,
    this.comment = '',
  });

  final String id;
  final String groupId;
  final String title;
  final int amount;
  final DateTime date;
  final ExpenseCategory category;
  final String payerId;
  final Map<String, int> split;
  final SplitMethod splitMethod;
  final String comment;

  Map<String, int> get shares => SplitCalculator.calculate(
    amount: amount,
    method: splitMethod,
    values: split,
  );

  int shareOf(String memberId) => shares[memberId] ?? 0;

  bool involves(String memberId) =>
      payerId == memberId || split.containsKey(memberId);

  @override
  List<Object?> get props => [
    id,
    groupId,
    title,
    amount,
    date,
    category,
    payerId,
    split,
    splitMethod,
    comment,
  ];
}
