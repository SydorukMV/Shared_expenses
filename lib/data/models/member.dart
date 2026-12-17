import 'package:equatable/equatable.dart';

class Member extends Equatable {
  const Member({
    required this.id,
    required this.name,
    this.email,
    this.photoUrl,
  });

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      email: map['email'] as String?,
      photoUrl: map['photoUrl'] as String?,
    );
  }

  final String id;
  final String name;
  final String? email;
  final String? photoUrl;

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

  Member copyWith({String? name, String? email, String? photoUrl}) {
    return Member(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
  };

  @override
  List<Object?> get props => [id, name, email, photoUrl];
}
