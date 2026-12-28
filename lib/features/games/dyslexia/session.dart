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
  String? selected;
  bool interrupted = false;

  bool get completed => selected != null;
  bool? get correct => completed ? selected == trial.correct : null;
  double? get responseMs =>
      completed ? (responseUs! - presentedUs!) / 1000 : null;
}

class LetterSession {
  LetterSession(this.sessionId, this.trials);

  final String sessionId;
  final List<Trial> trials;
  final List<TrialResult> results = [];
  Phase phase = Phase.waiting;
  SessionStatus status = SessionStatus.running;

  /// Call when the transition interval ends, before painting.
  void begin(int nowUs) {
    if (phase != Phase.waiting || results.length >= trials.length) return;
    results.add(TrialResult(trials[results.length], nowUs));
    phase = Phase.awaitingPresentation;
  }

  /// Call from a post-frame callback once the letters are drawn.
  void presented(int nowUs) {
    if (phase != Phase.awaitingPresentation) return;
    results.last.presentedUs = nowUs;
    phase = Phase.answering;
  }

  /// Returns true only for the first valid answer to the current trial.
  /// The trial id stops a late tap counting against the next question.
  bool answer(String trialId, String option, int nowUs) {
    if (phase != Phase.answering) return false;
    final r = results.last;
    if (r.trial.id != trialId || !r.trial.options.contains(option)) {
      return false;
    }
    r.selected = option;
    r.responseUs = nowUs;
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
class LetterMetrics {
  LetterMetrics(List<TrialResult> all)
      : done = all.where((r) => r.completed).toList();

  final List<TrialResult> done;

  double? _percent(Iterable<TrialResult> set) => set.isEmpty
      ? null
      : set.where((r) => r.correct!).length * 100 / set.length;

  int get correct => done.where((r) => r.correct!).length;
  int get incorrect => done.length - correct;
  double? get accuracy => _percent(done);
  double? get errorRate =>
      done.isEmpty ? null : incorrect * 100 / done.length;

  double? accuracyFor(Category c) =>
      _percent(done.where((r) => r.trial.category == c));
  double? accuracyAt(Level l) =>
      _percent(done.where((r) => r.trial.level == l));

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

  /// Sample standard deviation (n - 1); null with fewer than two answers.
  double? get sdMs {
    final x = _times;
    if (x.length < 2) return null;
    final mean = meanMs!;
    final sum = x.fold<double>(0, (s, v) => s + (v - mean) * (v - mean));
    return sqrt(sum / (x.length - 1));
  }

  Map<String, int> get errorsByTarget {
    final map = <String, int>{};
    for (final r in done.where((r) => !r.correct!)) {
      map.update(r.trial.target, (n) => n + 1, ifAbsent: () => 1);
    }
    return map;
  }
}
