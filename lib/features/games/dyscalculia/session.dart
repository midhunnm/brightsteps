import 'dart:math';

import 'trials.dart';

enum Phase { waiting, awaitingPresentation, answering, finished }

enum SessionStatus { running, completed, interrupted }

/// Times are microseconds from one session-long Stopwatch.
class TrialResult {
  TrialResult(this.trial, this.startUs);

  final Trial trial;
  final int startUs;
  int? presentedUs;
  int? responseUs;
  Side? selected;
  bool interrupted = false;

  bool get completed => selected != null;
  bool? get correct => completed ? selected == trial.correctSide : null;
  int? get selectedNumber => completed ? trial.valueOn(selected!) : null;
  double? get responseMs =>
      completed ? (responseUs! - presentedUs!) / 1000 : null;
}

class NumberSession {
  NumberSession(this.sessionId, this.trials);

  final String sessionId;
  final List<Trial> trials;
  final List<TrialResult> results = [];
  Phase phase = Phase.waiting;
  SessionStatus status = SessionStatus.running;

  void begin(int nowUs) {
    if (phase != Phase.waiting || results.length >= trials.length) return;
    results.add(TrialResult(trials[results.length], nowUs));
    phase = Phase.awaitingPresentation;
  }

  /// Call from a post-frame callback once both numbers are drawn.
  void presented(int nowUs) {
    if (phase != Phase.awaitingPresentation) return;
    results.last.presentedUs = nowUs;
    phase = Phase.answering;
  }

  /// Accepts only the first tap for the current trial.
  bool answer(String trialId, Side side, int nowUs) {
    if (phase != Phase.answering || results.last.trial.id != trialId) {
      return false;
    }
    results.last.selected = side;
    results.last.responseUs = nowUs;
    if (results.length == trials.length) {
      phase = Phase.finished;
      status = SessionStatus.completed;
    } else {
      phase = Phase.waiting;
    }
    return true;
  }

  void interrupt() {
    if (phase == Phase.finished) return;
    if (phase != Phase.waiting) results.last.interrupted = true;
    phase = Phase.finished;
    status = SessionStatus.interrupted;
  }
}

/// Null means no data. Values are unrounded; round only for display.
class NumberMetrics {
  NumberMetrics(this.all) : done = all.where((r) => r.completed).toList();

  final List<TrialResult> all;
  final List<TrialResult> done;

  double? _percent(Iterable<TrialResult> set) => set.isEmpty
      ? null
      : set.where((r) => r.correct!).length * 100 / set.length;

  int get correct => done.where((r) => r.correct!).length;
  int get incorrect => done.length - correct;
  double? get accuracy => _percent(done);
  double? get errorRate =>
      done.isEmpty ? null : incorrect * 100 / done.length;

  double? accuracyFor(NumberTag tag) =>
      _percent(done.where((r) => r.trial.tags.contains(tag)));

  /// Accuracy on trials where the greater number was shown on this side.
  double? accuracyWhenCorrectOn(Side side) =>
      _percent(done.where((r) => r.trial.correctSide == side));

  /// First trial start to last answer.
  double? get durationMs =>
      done.isEmpty ? null : (done.last.responseUs! - all.first.startUs) / 1000;

  List<double> get _times => [for (final r in done) r.responseMs!]..sort();

  double? get meanMs {
    final x = _times;
    return x.isEmpty ? null : x.reduce((a, b) => a + b) / x.length;
  }

  double? get medianMs {
    final x = _times;
    if (x.isEmpty) return null;
    final mid = x.length ~/ 2;
    return x.length.isOdd ? x[mid] : (x[mid - 1] + x[mid]) / 2;
  }

  /// Sample standard deviation (n - 1).
  double? get sdMs {
    final x = _times;
    if (x.length < 2) return null;
    final mean = meanMs!;
    final sum = x.fold<double>(0, (s, v) => s + (v - mean) * (v - mean));
    return sqrt(sum / (x.length - 1));
  }
}
