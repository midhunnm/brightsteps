import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:brightsteps/features/games/dyscalculia/session.dart';
import 'package:brightsteps/features/games/dyscalculia/trials.dart';

void main() {
  test('generated trials are valid and balanced at every level', () {
    for (final level in Level.values) {
      for (var seed = 0; seed < 50; seed++) {
        final list = generateTrials(level, Random(seed));
        expect(list.length, 30);
        expect(list.map((t) => t.id).toSet().length, 30);
        expect(list.every((t) => t.left != t.right), isTrue);
        expect(
            list.map((t) => {t.left, t.right}.toList()..sort()).map((p) => '$p')
                .toSet()
                .length,
            30);
        expect(list.where((t) => t.correctSide == Side.left).length, 15);
        expect(list.every((t) => t.tags.contains(NumberTag.values[level.index])),
            isTrue);
      }
    }
  });

  test('same seed gives same trials', () {
    String text(int seed) => generateTrials(Level.medium, Random(seed))
        .map((t) => '${t.left},${t.right}')
        .join(';');
    expect(text(3), text(3));
  });

  test('tags follow the numbers', () {
    expect(Trial(1, Level.easy, 2, 9).tags,
        {NumberTag.singleDigit, NumberTag.largeDifference});
    expect(Trial(2, Level.medium, 19, 20).tags,
        {NumberTag.twoDigit, NumberTag.close, NumberTag.placeValue});
    expect(Trial(3, Level.advanced, 101, 102).tags,
        {NumberTag.threeDigit, NumberTag.close});
  });

  test('scores answers, sides, categories and times', () {
    final s = NumberSession('s1', [
      Trial(1, Level.easy, 8, 5),
      Trial(2, Level.easy, 2, 7),
      Trial(3, Level.medium, 39, 42),
      Trial(4, Level.medium, 48, 49),
    ]);
    const picks = [Side.left, Side.right, Side.left, Side.right];
    const times = [1000, 2000, 3000, 6000];
    for (var i = 0; i < 4; i++) {
      s.begin(i * 10000000);
      s.presented(i * 10000000);
      final id = s.trials[i].id;
      final at = i * 10000000 + times[i] * 1000;
      expect(s.answer(id, picks[i], at), isTrue);
      expect(s.answer(id, picks[i], at + 1), isFalse);
    }
    final m = NumberMetrics(s.results);
    expect(s.status, SessionStatus.completed);
    expect(m.accuracy, 75);
    expect(m.errorRate, 25);
    expect(m.accuracyFor(NumberTag.singleDigit), 100);
    expect(m.accuracyFor(NumberTag.twoDigit), 50);
    expect(m.accuracyFor(NumberTag.placeValue), 0);
    expect(m.accuracyWhenCorrectOn(Side.left), 100);
    expect(m.accuracyWhenCorrectOn(Side.right), closeTo(66.667, 0.001));
    expect(m.meanMs, 3000);
    expect(m.medianMs, 2500);
    expect(m.sdMs, closeTo(2160.247, 0.001));
    expect(m.durationMs, 36000);
  });

  test('interrupted and empty data are not scored', () {
    final s = NumberSession('s2', [Trial(1, Level.easy, 8, 5)]);
    s.begin(0);
    s.presented(0);
    s.interrupt();
    expect(s.answer('trial_001', Side.left, 100), isFalse);
    final m = NumberMetrics(s.results);
    expect(s.status, SessionStatus.interrupted);
    expect(m.accuracy, isNull);
    expect(m.errorRate, isNull);
    expect(m.meanMs, isNull);
    expect(m.medianMs, isNull);
    expect(m.sdMs, isNull);
    expect(m.durationMs, isNull);
  });
}
