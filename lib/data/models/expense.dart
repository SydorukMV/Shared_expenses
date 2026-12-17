import 'package:cloud_firestore/cloud_firestore.dart';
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
    this.updatedBy = '',
  });

  factory Expense.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return Expense(
      id: snapshot.id,
      groupId: snapshot.reference.parent.parent!.id,
      title: data['title'] as String,
      amount: data['amount'] as int,
      date: (data['date'] as Timestamp).toDate(),
      category:
          ExpenseCategory.values.asNameMap()[data['category']] ??
          ExpenseCategory.other,
      payerId: data['payerId'] as String,
      split: Map<String, int>.from(data['split'] as Map),
      splitMethod:
          SplitMethod.values.asNameMap()[data['splitMethod']] ??
          SplitMethod.equal,
      comment: data['comment'] as String? ?? '',
      updatedBy: data['updatedBy'] as String? ?? '',
    );
  }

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
  final String updatedBy;

  Map<String, int> get shares => SplitCalculator.calculate(
    amount: amount,
    method: splitMethod,
    values: split,
  );

  int shareOf(String memberId) => shares[memberId] ?? 0;

  bool involves(String memberId) =>
      payerId == memberId || split.containsKey(memberId);

  Expense copyWith({String? updatedBy}) {
    return Expense(
      id: id,
      groupId: groupId,
      title: title,
      amount: amount,
      date: date,
      category: category,
      payerId: payerId,
      split: split,
      splitMethod: splitMethod,
      comment: comment,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  Map<String, Object?> toFirestore() => {
    'title': title,
    'amount': amount,
    'date': Timestamp.fromDate(date),
    'category': category.name,
    'payerId': payerId,
    'split': split,
    'splitMethod': splitMethod.name,
    'comment': comment,
    'updatedBy': updatedBy,
    'updatedAt': Timestamp.now(),
  };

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
    updatedBy,
  ];
}
