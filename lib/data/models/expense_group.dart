import 'package:cloud_firestore/cloud_firestore.dart';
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
    this.currency = 'UAH',
    this.settlements = const [],
  });

  factory ExpenseGroup.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return ExpenseGroup(
      id: snapshot.id,
      name: data['name'] as String,
      ownerId: data['ownerId'] as String,
      members: [
        for (final member in data['members'] as List)
          Member.fromMap(Map<String, dynamic>.from(member as Map)),
      ],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      description: data['description'] as String? ?? '',
      category:
          ExpenseCategory.values.asNameMap()[data['category']] ??
          ExpenseCategory.other,
      currency: data['currency'] as String? ?? 'UAH',
    );
  }

  final String id;
  final String name;
  final String ownerId;
  final List<Member> members;
  final DateTime createdAt;
  final String description;
  final ExpenseCategory category;
  final String currency;
  final List<Settlement> settlements;

  List<String> get memberIds => [for (final member in members) member.id];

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
      currency: currency,
      settlements: settlements ?? this.settlements,
    );
  }

  Map<String, Object?> toFirestore() => {
    'name': name,
    'description': description,
    'category': category.name,
    'currency': currency,
    'ownerId': ownerId,
    'memberIds': memberIds,
    'members': [for (final member in members) member.toMap()],
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.now(),
  };

  @override
  List<Object?> get props => [
    id,
    name,
    ownerId,
    members,
    createdAt,
    description,
    category,
    currency,
    settlements,
  ];
}
