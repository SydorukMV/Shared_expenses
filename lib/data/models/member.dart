import 'package:equatable/equatable.dart';

class Member extends Equatable {
  const Member({required this.id, required this.name, this.email});

  final String id;
  final String name;
  final String? email;

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();

  String get firstName => name.split(' ').first;

  String get shortName {
    final parts = name.split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.length < 2) return name;
    return '${parts.first} ${parts[1][0]}.';
  }

  String labelFor(String currentUserId) =>
      id == currentUserId ? '$name (ви)' : name;

  String shortLabelFor(String currentUserId) =>
      id == currentUserId ? '$firstName (ви)' : firstName;

  Member copyWith({String? name, String? email}) {
    return Member(id: id, name: name ?? this.name, email: email ?? this.email);
  }

  @override
  List<Object?> get props => [id, name, email];
}
