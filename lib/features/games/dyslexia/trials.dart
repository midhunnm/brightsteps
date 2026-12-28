import 'dart:math';

enum Level { easy, medium, advanced }

enum Category { uppercase, lowercase, similar, caseMatch }

enum MatchRule { exact, caseEquivalent }

class Trial {
  Trial(this.number, this.level, this.category, this.target, this.correct,
      List<String> options)
      : options = List.unmodifiable(options);

  final int number;
  final Level level;
  final Category category;
  final String target;
  final String correct;
  final List<String> options;

  String get id => 'trial_${number.toString().padLeft(3, '0')}';
  MatchRule get rule => category == Category.caseMatch
      ? MatchRule.caseEquivalent
      : MatchRule.exact;
  String get targetCase =>
      target == target.toUpperCase() ? 'upper' : 'lower';
}

const _lower = 'abcdefghijklmnopqrstuvwxyz';
const _easy = 'ABHKMOSTXZ';
const similarGroups = ['bdpq', 'mn', 'uv', 'ce', 'il'];

const levelCategories = {
  Level.easy: [Category.uppercase],
  Level.medium: Category.values,
  Level.advanced: [Category.similar, Category.caseMatch],
};

/// Pass a seeded Random for a reproducible set.
List<Trial> generateTrials(Level level, Random random, {int count = 30}) {
  final categories = levelCategories[level]!;
  final plan = [
    for (var i = 0; i < count; i++) categories[i % categories.length]
  ]..shuffle(random);

  // Each answer position is used about equally, never three times in a row.
  final positions = [for (var i = 0; i < count; i++) i % 4];
  do {
    positions.shuffle(random);
  } while (Iterable<int>.generate(max(0, count - 2)).any((i) =>
      positions[i] == positions[i + 1] && positions[i] == positions[i + 2]));

  final decks = <Category, List<String>>{};
  String? previous;

  String nextTarget(Category c) {
    var deck = decks[c] ?? [];
    if (deck.isEmpty) {
      final pool = switch (c) {
        Category.uppercase =>
          level == Level.easy ? _easy : _lower.toUpperCase(),
        Category.similar => similarGroups.join(),
        _ => _lower,
      };
      deck = pool.split('')..shuffle(random);
      decks[c] = deck;
    }
    var i = deck.indexWhere((l) => l.toLowerCase() != previous);
    if (i < 0) i = 0;
    final letter = deck.removeAt(i);
    previous = letter.toLowerCase();
    return letter;
  }

  return List.generate(count, (i) {
    final category = plan[i];
    var target = nextTarget(category);
    var correct = target;
    List<String> pool;
    var partners = <String>[];

    if (category == Category.uppercase) {
      pool = (level == Level.easy ? _easy : _lower.toUpperCase()).split('');
    } else {
      pool = _lower.split('');
      if (category == Category.similar) {
        final group = similarGroups.firstWhere((g) => g.contains(target));
        partners = group.split('')..remove(target);
        partners.shuffle(random);
      }
      if (category == Category.caseMatch) {
        target = target.toUpperCase();
      }
    }

    pool.removeWhere((l) => l == correct || partners.contains(l));
    pool.shuffle(random);
    final options = [...partners, ...pool].take(3).toList()
      ..insert(positions[i], correct);
    return Trial(i + 1, level, category, target, correct, options);
  });
}
