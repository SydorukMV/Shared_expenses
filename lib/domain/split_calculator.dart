import '../data/models/split_method.dart';

abstract final class SplitCalculator {
  static Map<String, int> calculate({
    required int amount,
    required SplitMethod method,
    required Map<String, int> values,
  }) {
    return switch (method) {
      SplitMethod.equal => distribute(amount, {
        for (final memberId in values.keys) memberId: 1,
      }),
      SplitMethod.shares => distribute(amount, values),
      SplitMethod.amounts => Map.of(values),
    };
  }

  static Map<String, int> distribute(int amount, Map<String, int> weights) {
    final totalWeight = weights.values.fold(0, (sum, weight) => sum + weight);
    if (amount <= 0 || totalWeight <= 0) {
      return {for (final memberId in weights.keys) memberId: 0};
    }

    final shares = <String, int>{};
    var distributed = 0;
    for (final MapEntry(key: memberId, value: weight) in weights.entries) {
      final share = amount * weight ~/ totalWeight;
      shares[memberId] = share;
      distributed += share;
    }

    var remainder = amount - distributed;
    for (final MapEntry(key: memberId, value: weight) in weights.entries) {
      if (remainder == 0) break;
      if (weight <= 0) continue;
      shares[memberId] = shares[memberId]! + 1;
      remainder--;
    }
    return shares;
  }
}
