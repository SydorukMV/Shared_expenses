import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl,
    this.createdAt,
  });

  factory AppUser.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return AppUser(
      uid: snapshot.id,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  final String uid;
  final String fullName;
  final String email;
  final String? photoUrl;
  final DateTime? createdAt;

  String get displayName {
    if (fullName.trim().isNotEmpty) return fullName.trim();
    return email.split('@').first;
  }

  String get initials {
    final letters = fullName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    if (letters.isNotEmpty) return letters;
    return email.isEmpty ? '?' : email[0].toUpperCase();
  }

  Map<String, Object?> toFirestore() => {
    'fullName': fullName,
    'email': email,
    'emailLower': email.toLowerCase(),
    'photoUrl': photoUrl,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    'updatedAt': Timestamp.now(),
  };

  @override
  List<Object?> get props => [uid, fullName, email, photoUrl, createdAt];
}
