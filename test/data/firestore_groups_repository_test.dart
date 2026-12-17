import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_expenses/data/models/app_user.dart';
import 'package:shared_expenses/data/models/expense.dart';
import 'package:shared_expenses/data/models/expense_category.dart';
import 'package:shared_expenses/data/models/expense_group.dart';
import 'package:shared_expenses/data/models/member.dart';
import 'package:shared_expenses/data/models/settlement.dart';
import 'package:shared_expenses/data/models/split_method.dart';
import 'package:shared_expenses/data/repositories/firestore_groups_repository.dart';
import 'package:shared_expenses/data/repositories/firestore_users_repository.dart';

void main() {
  const me = Member(id: 'u1', name: 'Олена Коваль', email: 'olena@test.dev');
  const taras = Member(id: 'u2', name: 'Тарас Бойко', email: 'taras@test.dev');
  const guest = Member(id: 'g1', name: 'Андрій');

  late FakeFirebaseFirestore firestore;
  late FirestoreGroupsRepository repository;

  ExpenseGroup group(String id, List<Member> members, {int day = 1}) {
    return ExpenseGroup(
      id: id,
      name: 'Група $id',
      ownerId: members.first.id,
      members: members,
      createdAt: DateTime(2026, 12, day),
      category: ExpenseCategory.trip,
    );
  }

  Expense expense(String id, String groupId, int amount, {int day = 10}) {
    return Expense(
      id: id,
      groupId: groupId,
      title: 'Витрата $id',
      amount: amount,
      date: DateTime(2026, 12, day),
      category: ExpenseCategory.groceries,
      payerId: me.id,
      split: {me.id: 1, taras.id: 1},
      splitMethod: SplitMethod.equal,
      updatedBy: me.id,
    );
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreGroupsRepository(firestore: firestore);
  });

  test('зберігає групу з полями memberIds і members', () async {
    await repository.saveGroup(group('trip', [me, taras, guest]));

    final data = (await firestore.doc('groups/trip').get()).data()!;
    expect(data['memberIds'], ['u1', 'u2', 'g1']);
    expect((data['members'] as List).first['name'], 'Олена Коваль');
    expect(data['currency'], 'UAH');
  });

  test('повертає лише групи, у яких користувач є учасником', () async {
    await repository.saveGroup(group('trip', [me, taras], day: 1));
    await repository.saveGroup(group('flat', [me, guest], day: 5));
    await repository.saveGroup(group('other', [taras]));

    final groups = await repository.watchGroups(me.id).first;
    expect([for (final g in groups) g.id], ['flat', 'trip']);
  });

  test('об\'єднує витрати з підколекцій усіх груп користувача', () async {
    await repository.saveGroup(group('trip', [me, taras]));
    await repository.saveGroup(group('flat', [me, taras]));
    await repository.saveExpense(expense('e1', 'trip', 120000, day: 3));
    await repository.saveExpense(expense('e2', 'flat', 50000, day: 7));

    final expenses = await repository.watchExpenses(me.id).first;
    expect([for (final e in expenses) e.id], ['e2', 'e1']);
    expect(expenses.last.groupId, 'trip');
    expect(expenses.last.shares, {'u1': 60000, 'u2': 60000});
  });

  test('додає погашення боргів до групи з підколекції settlements', () async {
    await repository.saveGroup(group('trip', [me, taras]));
    await repository.addSettlement(
      'trip',
      Settlement(
        id: 's1',
        fromId: taras.id,
        toId: me.id,
        amount: 30000,
        date: DateTime(2026, 12, 12),
      ),
    );

    final groups = await repository.watchGroups(me.id).first;
    expect(groups.single.settlements.single.amount, 30000);
  });

  test('потік оновлюється після зміни та видалення витрат', () async {
    await repository.saveGroup(group('trip', [me, taras]));
    final stream = repository.watchExpenses(me.id);
    final counts = stream.map((items) => items.length).take(3).toList();

    await Future<void>.delayed(Duration.zero);
    await repository.saveExpense(expense('e1', 'trip', 1000));
    await Future<void>.delayed(Duration.zero);
    await repository.deleteExpense(expense('e1', 'trip', 1000));

    expect(await counts, [0, 1, 0]);
  });

  test('видаляє групу разом із витратами та платежами', () async {
    await repository.saveGroup(group('trip', [me, taras]));
    await repository.saveExpense(expense('e1', 'trip', 1000));
    await repository.addSettlement(
      'trip',
      Settlement(
        id: 's1',
        fromId: taras.id,
        toId: me.id,
        amount: 500,
        date: DateTime(2026, 12, 12),
      ),
    );

    await repository.deleteGroup('trip');

    expect((await firestore.doc('groups/trip').get()).exists, isFalse);
    expect((await firestore.collection('groups/trip/expenses').get()).size, 0);
    expect(
      (await firestore.collection('groups/trip/settlements').get()).size,
      0,
    );
  });

  test('оновлює ім\'я та фото користувача в усіх його групах', () async {
    await repository.saveGroup(group('trip', [me, taras]));
    await repository.saveGroup(group('flat', [taras, me]));

    await repository.updateMemberProfile(
      const AppUser(
        uid: 'u1',
        fullName: 'Олена Іваненко',
        email: 'olena@test.dev',
        photoUrl: 'https://example.com/a.png',
      ),
    );

    final groups = await repository.watchGroups(me.id).first;
    for (final g in groups) {
      final member = g.memberById(me.id)!;
      expect(member.name, 'Олена Іваненко');
      expect(member.photoUrl, 'https://example.com/a.png');
    }
  });

  test('знаходить зареєстрованого учасника за email', () async {
    final users = FirestoreUsersRepository(firestore: firestore);
    await users.saveProfile(
      const AppUser(
        uid: 'u2',
        fullName: 'Тарас Бойко',
        email: 'Taras@Test.dev',
      ),
    );

    final linked = await users.linkMember(
      const Member(id: 'tmp', name: 'taras', email: 'taras@test.dev'),
    );
    final unknown = await users.linkMember(
      const Member(id: 'tmp2', name: 'x', email: 'nobody@test.dev'),
    );

    expect(linked.id, 'u2');
    expect(linked.name, 'Тарас Бойко');
    expect(unknown.id, 'tmp2');
  });
}
