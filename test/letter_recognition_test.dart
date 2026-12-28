import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:brightsteps/features/games/dyslexia/session.dart';
import 'package:brightsteps/features/games/dyslexia/trials.dart';

Trial trial(int n, Category c, String target, String correct, String other) =>
    Trial(n, Level.medium, c, target, correct, [correct, other, 'x', 'z']);

void main() {
  test('generated trials are valid at every level', () {
    for (final level in Level.values) {
      for (var seed = 0; seed < 100; seed++) {
        final list = generateTrials(level, Random(seed));
        expect(list.length, 30);
        expect(list.map((t) => t.id).toSet().length, 30);
        final positions = [0, 0, 0, 0];
        for (final t in list) {
          expect(t.options.toSet().length, 4);
          expect(t.options.where((o) => o == t.correct).length, 1);
          positions[t.options.indexOf(t.correct)]++;
          if (t.rule == MatchRule.exact) {
            expect(t.correct, t.target);
          } else {
            expect(t.correct, t.target.toLowerCase());
            expect(t.correct, isNot(t.target));
          }
        }
        expect(positions.every((n) => n == 7 || n == 8), isTrue);
      }
    }
  });

  test('same seed gives same trials', () {
    String text(int seed) => generateTrials(Level.medium, Random(seed))
        .map((t) => '${t.target}${t.options.join()}')
        .join();
    expect(text(7), text(7));
  });

  test('scores answers, categories, times and errors', () {
    final s = LetterSession('s1', [
      trial(1, Category.uppercase, 'A', 'A', 'B'),
      trial(2, Category.lowercase, 'a', 'a', 'o'),
      trial(3, Category.similar, 'b', 'b', 'd'),
      trial(4, Category.caseMatch, 'M', 'm', 'n'),
    ]);
    const picks = ['A', 'a', 'd', 'm'];
    const times = [1000, 2000, 3000, 6000];
    for (var i = 0; i < 4; i++) {
      s.begin(i * 10000000);
      s.presented(i * 10000000);
      final id = s.trials[i].id;
      final at = i * 10000000 + times[i] * 1000;
      expect(s.answer(id, picks[i], at), isTrue);
      expect(s.answer(id, picks[i], at + 1), isFalse);
    }
    final m = LetterMetrics(s.results);
    expect(s.status, SessionStatus.completed);
    expect(m.accuracy, 75);
    expect(m.errorRate, 25);
    expect(m.accuracyFor(Category.uppercase), 100);
    expect(m.accuracyFor(Category.lowercase), 100);
    expect(m.accuracyFor(Category.similar), 0);
    expect(m.accuracyFor(Category.caseMatch), 100);
    expect(m.meanMs, 3000);
    expect(m.medianMs, 2500);
    expect(m.sdMs, closeTo(2160.247, 0.001));
    expect(m.errorsByTarget, {'b': 1});
  });

  test('interrupted and empty data are not scored', () {
    final s = LetterSession('s2', generateTrials(Level.easy, Random(1)));
    s.begin(0);
    s.presented(0);
    s.interrupt();
    final first = s.trials.first;
    expect(s.answer(first.id, first.correct, 100), isFalse);
    final m = LetterMetrics(s.results);
    expect(s.status, SessionStatus.interrupted);
    expect(m.accuracy, isNull);
    expect(m.errorRate, isNull);
    expect(m.meanMs, isNull);
    expect(m.medianMs, isNull);
    expect(m.sdMs, isNull);
  });
}
