import 'package:flutter_test/flutter_test.dart';
import 'package:shared_expenses/data/mock_data.dart';
import 'package:shared_expenses/data/models/member.dart';
import 'package:shared_expenses/domain/group_summary.dart';

void main() {
  const me = Member(id: 'me', name: 'Олена Коваль');
  final data = MockData.seed(me);

  GroupSummary summaryOf(String groupId) => GroupSummary.calculate(
    data.groups.firstWhere((group) => group.id == groupId),
    data.expenses,
  );

  group('GroupSummary', () {
    test('рахує загальні витрати й баланси учасників', () {
      final summary = summaryOf('trip');

      expect(summary.total, 690000);
      expect(summary.balanceOf('me'), 90000);
      expect(summary.balanceOf('taras'), 160000);
      expect(summary.balanceOf('iryna'), -100000);
      expect(summary.balanceOf('andrii'), -150000);
    });

    test('зводить кількість переказів до мінімуму', () {
      final summary = summaryOf('trip');
      final debts = [
        for (final debt in summary.debts)
          '${debt.from.id}->${debt.to.id}:${debt.amount}',
      ];

      expect(debts, [
        'andrii->taras:150000',
        'iryna->me:90000',
        'iryna->taras:10000',
      ]);
      expect(summary.pairwiseTransfers, 5);
    });

    test('враховує погашені борги', () {
      expect(summaryOf('birthday').balanceOf('me'), 0);
      expect(summaryOf('flat').balanceOf('me'), -35000);
    });

    test('сума балансів групи дорівнює нулю', () {
      for (final group in data.groups) {
        final summary = summaryOf(group.id);
        final sum = summary.balances.fold(0, (s, b) => s + b.balance);
        expect(sum, 0, reason: group.name);
      }
    });
  });
}
