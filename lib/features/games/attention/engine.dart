import 'dart:math';

enum Stimulus { go, noGo }

enum Outcome {
  correctHit,
  omission,
  correctRejection,
  commission,
  anticipatory,
  interrupted,
}

enum SessionStatus { running, completed, interrupted }

enum Phase { waiting, awaitingOnset, responseOpen, finished }

/// Defaults are starting points only and are not clinically validated.
class GoNoGoConfig {
  const GoNoGoConfig({
    this.totalTrials = 60,
    this.noGoRatio = 0.25,
    this.stimulusMs = 800,
    this.responseWindowMs = 1200,
    this.minIsiMs = 600,
    this.maxIsiMs = 1200,
    this.minReactionMs = 100,
    this.maxGoRun = 8,
    this.maxNoGoRun = 2,
  });

  final int totalTrials;
  final double noGoRatio;
  final int stimulusMs;
  final int responseWindowMs;
  final int minIsiMs;
  final int maxIsiMs;

  /// Faster taps are treated as guesses and the trial is excluded.
  final int minReactionMs;
  final int maxGoRun;
  final int maxNoGoRun;
}

List<Stimulus> generateTrials(GoNoGoConfig c, Random random) {
  final noGo = (c.totalTrials * c.noGoRatio).round();
  final list = [
    for (var i = 0; i < c.totalTrials; i++)
      i < noGo ? Stimulus.noGo : Stimulus.go,
  ];
  for (var attempt = 0; attempt < 10000; attempt++) {
    list.shuffle(random);
    var run = 0;
    Stimulus? previous;
    final valid = list.every((s) {
      run = s == previous ? run + 1 : 1;
      previous = s;
      return run <= (s == Stimulus.go ? c.maxGoRun : c.maxNoGoRun);
    });
    if (valid) return List.unmodifiable(list);
  }
  throw ArgumentError('Run limits cannot be met with this trial mix.');
}

/// All times are microseconds read from one session-long Stopwatch.
class TrialRecord {
  TrialRecord(this.number, this.stimulus, this.startUs);

  final int number;
  final Stimulus stimulus;
  final int startUs;
  int? onsetUs;
  int? responseUs;
  Outcome? outcome;

  String get id => 'trial_${number.toString().padLeft(3, '0')}';
  bool get responded => responseUs != null;
  bool get interrupted => outcome == Outcome.interrupted;
  bool get correct =>
      outcome == Outcome.correctHit || outcome == Outcome.correctRejection;
  bool get valid =>
      outcome != null &&
      outcome != Outcome.anticipatory &&
      outcome != Outcome.interrupted;
  int? get reactionMs => responseUs == null || onsetUs == null
      ? null
      : (responseUs! - onsetUs!) ~/ 1000;
}

/// State machine. The UI owns the timers and calls these methods.
class GoNoGoSession {
  GoNoGoSession(this.sequence, {this.config = const GoNoGoConfig()});

  final List<Stimulus> sequence;
  final GoNoGoConfig config;
  final List<TrialRecord> trials = [];

  Phase phase = Phase.waiting;
  SessionStatus status = SessionStatus.running;
  int prematureTaps = 0;
  int duplicateTaps = 0;
  int lateTaps = 0;

  bool _lateTapPossible = false;

  /// Call when the inter-stimulus interval ends, before painting.
  void beginTrial(int nowUs) {
    if (phase != Phase.waiting || trials.length >= sequence.length) return;
    trials.add(TrialRecord(trials.length + 1, sequence[trials.length], nowUs));
    phase = Phase.awaitingOnset;
    _lateTapPossible = false;
  }

  /// Call from a post-frame callback once the stimulus has been drawn.
  void stimulusShown(int nowUs) {
    if (phase != Phase.awaitingOnset) return;
    trials.last.onsetUs = nowUs;
    phase = Phase.responseOpen;
  }

  void tap(int nowUs) {
    if (phase == Phase.finished) return;
    if (phase == Phase.responseOpen) {
      final trial = trials.last;
      if (nowUs - trial.onsetUs! > config.responseWindowMs * 1000) {
        // The tap arrived before the window timer fired.
        closeWindow(nowUs);
        lateTaps++;
        _lateTapPossible = false;
      } else if (trial.responded) {
        duplicateTaps++;
      } else {
        trial.responseUs = nowUs;
      }
    } else if (phase == Phase.waiting && _lateTapPossible) {
      lateTaps++;
      _lateTapPossible = false;
    } else {
      prematureTaps++;
    }
  }

  /// Scores the current trial exactly once.
  void closeWindow(int nowUs) {
    if (phase != Phase.responseOpen) return;
    final trial = trials.last;
    final rt = trial.reactionMs;
    if (rt != null && rt < config.minReactionMs) {
      trial.outcome = Outcome.anticipatory;
    } else if (trial.stimulus == Stimulus.go) {
      trial.outcome = trial.responded ? Outcome.correctHit : Outcome.omission;
    } else {
      trial.outcome =
          trial.responded ? Outcome.commission : Outcome.correctRejection;
    }
    _lateTapPossible = !trial.responded;
    if (trials.length == sequence.length) {
      phase = Phase.finished;
      status = SessionStatus.completed;
    } else {
      phase = Phase.waiting;
    }
  }

  /// App paused or child exited. The session cannot be resumed or completed.
  void interrupt() {
    if (phase == Phase.finished) return;
    if (phase != Phase.waiting) trials.last.outcome = Outcome.interrupted;
    phase = Phase.finished;
    status = SessionStatus.interrupted;
  }
}
