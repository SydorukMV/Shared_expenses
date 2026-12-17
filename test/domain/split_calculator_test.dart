import 'package:flutter_test/flutter_test.dart';
import 'package:shared_expenses/data/models/split_method.dart';
import 'package:shared_expenses/domain/split_calculator.dart';

void main() {
  group('SplitCalculator', () {
    test('ділить суму порівну й розподіляє залишок по копійці', () {
      final shares = SplitCalculator.calculate(
        amount: 85000,
        method: SplitMethod.equal,
        values: {'a': 1, 'b': 1, 'c': 1},
      );

      expect(shares, {'a': 28334, 'b': 28333, 'c': 28333});
    });

    test('ділить суму пропорційно часткам', () {
      final shares = SplitCalculator.calculate(
        amount: 120000,
        method: SplitMethod.shares,
        values: {'a': 2, 'b': 1, 'c': 1},
      );

      expect(shares, {'a': 60000, 'b': 30000, 'c': 30000});
    });

    test('залишає точні суми без змін', () {
      final shares = SplitCalculator.calculate(
        amount: 90000,
        method: SplitMethod.amounts,
        values: {'a': 30000, 'b': 60000},
      );

      expect(shares, {'a': 30000, 'b': 60000});
    });

    test('повертає нульові частки для нульової суми', () {
      final shares = SplitCalculator.calculate(
        amount: 0,
        method: SplitMethod.equal,
        values: {'a': 1, 'b': 1},
      );

      expect(shares, {'a': 0, 'b': 0});
    });
  });
}
