import 'package:equatable/equatable.dart';

class Settlement extends Equatable {
  const Settlement({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
  });

  final String id;
  final String fromId;
  final String toId;
  final int amount;
  final DateTime date;

  @override
  List<Object?> get props => [id, fromId, toId, amount, date];
}
