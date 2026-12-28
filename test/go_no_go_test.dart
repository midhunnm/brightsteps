import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:brightsteps/features/games/attention/engine.dart';
import 'package:brightsteps/features/games/attention/metrics.dart';
const g = Stimulus.go;
const n = Stimulus.noGo;

/// Runs one trial per entry; a null reaction time means no tap.
GoNoGoSession run(List<Stimulus> seq, List<int?> times) {
  final s = GoNoGoSession(seq);
  for (var i = 0; i < times.length; i++) {
    final start = i * 3000000;
    s.beginTrial(start);
    s.stimulusShown(start);
    final rt = times[i];
    if (rt != null) s.tap(start + rt * 1000);
    s.closeWindow(start + 1200000);
  }
  return s;
}

void main() {
  test('classifies all four responses and computes rates', () {
    final s = run([g, g, n, n], [300, null, null, 400]);
    expect(s.trials.map((t) => t.outcome), [
      Outcome.correctHit,
      Outcome.omission,
      Outcome.correctRejection,
      Outcome.commission,
    ]);
    final m = GoNoGoMetrics(s.trials);
    expect(m.goAccuracy, 50);
    expect(m.noGoAccuracy, 50);
    expect(m.overallAccuracy, 50);
    expect(m.omissionRate, 50);
    expect(m.commissionRate, 50);
    expect(s.status, SessionStatus.completed);
  });

  test('mean, median and SD use correct Go times only', () {
    final m = GoNoGoMetrics(run([g, g, g, n], [200, 300, 700, 150]).trials);
    expect(m.meanReactionMs, 400);
    expect(m.medianReactionMs, 300);
    expect(m.reactionSdMs, closeTo(264.575, 0.001));
  });

  test('empty data gives null, not zero', () {
    final m = GoNoGoMetrics([]);
    expect(m.goAccuracy, isNull);
    expect(m.noGoAccuracy, isNull);
    expect(m.overallAccuracy, isNull);
    expect(m.meanReactionMs, isNull);
    expect(m.medianReactionMs, isNull);
    expect(m.reactionSdMs, isNull);
  });

  test('duplicate, premature, late and anticipatory taps', () {
    final s = GoNoGoSession([g, g]);
    s.tap(0);
    s.beginTrial(0);
    s.stimulusShown(0);
    s.tap(50000);
    s.tap(60000);
    s.closeWindow(1200000);
    s.beginTrial(2000000);
    s.stimulusShown(2000000);
    s.tap(3300000);
    expect(s.prematureTaps, 1);
    expect(s.duplicateTaps, 1);
    expect(s.lateTaps, 1);
    expect(s.trials.first.outcome, Outcome.anticipatory);
    expect(s.trials.last.outcome, Outcome.omission);
    expect(GoNoGoMetrics(s.trials).validTrials, 1);
  });

  test('interruption is excluded and cannot be completed', () {
    final s = GoNoGoSession([g, g]);
    s.beginTrial(0);
    s.stimulusShown(0);
    s.interrupt();
    s.closeWindow(1200000);
    s.beginTrial(2000000);
    expect(s.status, SessionStatus.interrupted);
    expect(s.trials.single.interrupted, isTrue);
    expect(GoNoGoMetrics(s.trials).validTrials, 0);
  });

  test('generator keeps the mix and run limits', () {
    for (var seed = 0; seed < 100; seed++) {
      final list = generateTrials(const GoNoGoConfig(), Random(seed));
      expect(list.where((s) => s == n).length, 15);
      final text = list.map((s) => s == g ? 'g' : 'n').join();
      expect(text.contains('nnn'), isFalse);
      expect(text.contains('g' * 9), isFalse);
    }
  });
}
