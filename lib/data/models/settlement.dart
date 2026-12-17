import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Settlement extends Equatable {
  const Settlement({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
    this.createdBy = '',
  });

  factory Settlement.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return Settlement(
      id: snapshot.id,
      fromId: data['fromId'] as String,
      toId: data['toId'] as String,
      amount: data['amount'] as int,
      date: (data['date'] as Timestamp).toDate(),
      createdBy: data['createdBy'] as String? ?? '',
    );
  }

  final String id;
  final String fromId;
  final String toId;
  final int amount;
  final DateTime date;
  final String createdBy;

  Map<String, Object?> toFirestore() => {
    'fromId': fromId,
    'toId': toId,
    'amount': amount,
    'date': Timestamp.fromDate(date),
    'createdBy': createdBy,
  };

  @override
  List<Object?> get props => [id, fromId, toId, amount, date, createdBy];
}
