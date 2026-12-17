import '../models/app_user.dart';
import '../models/member.dart';

abstract interface class UsersRepository {
  Future<void> saveProfile(AppUser user);

  Future<AppUser?> findByEmail(String email);

  Future<Member> linkMember(Member member);
}
