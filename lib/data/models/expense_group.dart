import 'package:equatable/equatable.dart';

import 'expense_category.dart';
import 'member.dart';
import 'settlement.dart';

class ExpenseGroup extends Equatable {
  const ExpenseGroup({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.members,
    required this.createdAt,
    this.description = '',
    this.category = ExpenseCategory.other,
    this.settlements = const [],
  });

  final String id;
  final String name;
  final String ownerId;
  final List<Member> members;
  final DateTime createdAt;
  final String description;
  final ExpenseCategory category;
  final List<Settlement> settlements;

  Member? memberById(String memberId) {
    for (final member in members) {
      if (member.id == memberId) return member;
    }
    return null;
  }

  ExpenseGroup copyWith({
    String? name,
    String? description,
    ExpenseCategory? category,
    List<Member>? members,
    List<Settlement>? settlements,
  }) {
    return ExpenseGroup(
      id: id,
      name: name ?? this.name,
      ownerId: ownerId,
      members: members ?? this.members,
      createdAt: createdAt,
      description: description ?? this.description,
      category: category ?? this.category,
      settlements: settlements ?? this.settlements,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    ownerId,
    members,
    createdAt,
    description,
    category,
    settlements,
  ];
}
