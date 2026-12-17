import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/member.dart';
import 'data_failure.dart';
import 'users_repository.dart';

class FirestoreUsersRepository implements UsersRepository {
  FirestoreUsersRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<AppUser> get _users => _firestore
      .collection('users')
      .withConverter(
        fromFirestore: AppUser.fromFirestore,
        toFirestore: (user, _) => user.toFirestore(),
      );

  @override
  Future<void> saveProfile(AppUser user) async {
    try {
      await _users.doc(user.uid).set(user, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw DataFailure.fromFirebase(error);
    }
  }

  @override
  Future<AppUser?> findByEmail(String email) async {
    try {
      final snapshot = await _users
          .where('emailLower', isEqualTo: email.trim().toLowerCase())
          .limit(1)
          .get();
      return snapshot.docs.firstOrNull?.data();
    } on FirebaseException catch (error) {
      throw DataFailure.fromFirebase(error);
    }
  }

  @override
  Future<Member> linkMember(Member member) async {
    final email = member.email;
    if (email == null) return member;
    final user = await findByEmail(email);
    if (user == null) return member;
    return Member(
      id: user.uid,
      name: user.displayName,
      email: user.email,
      photoUrl: user.photoUrl,
    );
  }
}
