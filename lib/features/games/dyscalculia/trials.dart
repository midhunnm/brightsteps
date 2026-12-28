import 'dart:math';

enum Level { easy, medium, advanced }

enum Side { left, right }

enum NumberTag {
  singleDigit,
  twoDigit,
  threeDigit,
  close,
  largeDifference,
  placeValue,
}

/// True if the larger number has a smaller digit in some place (42 vs 39).
bool isPlaceValuePair(int a, int b) {
  final big = '${max(a, b)}';
  final small = '${min(a, b)}';
  if (big.length != small.length) return false;
  return Iterable<int>.generate(big.length)
      .any((i) => int.parse(big[i]) < int.parse(small[i]));
}

const _largeGap = {1: 5, 2: 25, 3: 200};
const closeGap = 3;

class Trial {
  Trial(this.number, this.level, this.left, this.right) : assert(left != right);

  final int number;
  final Level level;
  final int left;
  final int right;

  String get id => 'trial_${number.toString().padLeft(3, '0')}';
  int get greater => max(left, right);
  Side get correctSide => left > right ? Side.left : Side.right;
  int valueOn(Side side) => side == Side.left ? left : right;

  /// Derived from the numbers, so one trial can belong to several categories.
  Set<NumberTag> get tags {
    final digits = '$greater'.length;
    final sameLength = '${min(left, right)}'.length == digits;
    final gap = (left - right).abs();
    return {
      if (sameLength) NumberTag.values[digits - 1],
      if (gap <= closeGap) NumberTag.close,
      if (gap >= _largeGap[digits]!) NumberTag.largeDifference,
      if (isPlaceValuePair(left, right)) NumberTag.placeValue,
    };
  }
}

/// No number pair repeats. Pass a seeded Random for a reproducible set.
List<Trial> generateTrials(Level level, Random random, {int count = 30}) {
  final digits = level.index + 1;
  final low = digits == 1 ? 0 : (digits == 2 ? 10 : 100);
  final high = digits == 1 ? 9 : (digits == 2 ? 99 : 999);

  bool gapAtLeast2(int a, int b) => (a - b).abs() >= 2;
  bool close(int a, int b) => (a - b).abs() <= closeGap;
  bool large(int a, int b) => (a - b).abs() >= _largeGap[digits]!;

  final kinds = switch (level) {
    Level.easy => [gapAtLeast2],
    Level.medium => [close, large, isPlaceValuePair],
    Level.advanced => [close, isPlaceValuePair],
  };
  final plan = [for (var i = 0; i < count; i++) kinds[i % kinds.length]]
    ..shuffle(random);

  // Half of the correct answers on each side, never more than three in a row.
  final sides = [for (var i = 0; i < count; i++) Side.values[i % 2]];
  do {
    sides.shuffle(random);
  } while (Iterable<int>.generate(max(0, count - 3))
      .any((i) => sides.sublist(i, i + 4).toSet().length == 1));

  int pick() => low + random.nextInt(high - low + 1);
  final used = <int>{};

  return List.generate(count, (i) {
    for (var attempt = 0; attempt < 100000; attempt++) {
      final a = pick();
      final b = pick();
      if (a == b || !plan[i](a, b)) continue;
      final small = min(a, b);
      final big = max(a, b);
      if (!used.add(small * 1000 + big)) continue;
      final leftIsBig = sides[i] == Side.left;
      return Trial(
          i + 1, level, leftIsBig ? big : small, leftIsBig ? small : big);
    }
    throw ArgumentError('Not enough unique pairs for $count trials.');
  });
}
