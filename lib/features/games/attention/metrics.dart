import 'dart:math';

import 'engine.dart';

/// A null value means there was no data; it is never replaced by zero.
class GoNoGoMetrics {
  GoNoGoMetrics(List<TrialRecord> trials)
      : presented = trials.where((t) => t.onsetUs != null).length,
        _valid = trials.where((t) => t.valid).toList();

  final int presented;
  final List<TrialRecord> _valid;

  int _count(Outcome o) => _valid.where((t) => t.outcome == o).length;
  double? _percent(int part, int whole) =>
      whole == 0 ? null : part * 100 / whole;

  int get validTrials => _valid.length;
  int get hits => _count(Outcome.correctHit);
  int get omissions => _count(Outcome.omission);
  int get correctRejections => _count(Outcome.correctRejection);
  int get commissions => _count(Outcome.commission);

  double? get goAccuracy => _percent(hits, hits + omissions);
  double? get noGoAccuracy =>
      _percent(correctRejections, correctRejections + commissions);
  double? get overallAccuracy =>
      _percent(hits + correctRejections, validTrials);
  double? get omissionRate => _percent(omissions, hits + omissions);
  double? get commissionRate =>
      _percent(commissions, correctRejections + commissions);

  /// Reaction times of correct Go responses only, sorted.
  List<int> get _times => [
        for (final t in _valid)
          if (t.outcome == Outcome.correctHit) t.reactionMs!,
      ]..sort();

  double? get meanReactionMs {
    final x = _times;
    return x.isEmpty ? null : x.reduce((a, b) => a + b) / x.length;
  }

  double? get medianReactionMs {
    final x = _times;
    if (x.isEmpty) return null;
    final mid = x.length ~/ 2;
    return x.length.isOdd ? x[mid].toDouble() : (x[mid - 1] + x[mid]) / 2;
  }

  /// Sample standard deviation; needs at least two correct Go responses.
  double? get reactionSdMs {
    final x = _times;
    final mean = meanReactionMs;
    if (x.length < 2 || mean == null) return null;
    final sum = x.fold<double>(0, (s, v) => s + (v - mean) * (v - mean));
    return sqrt(sum / (x.length - 1));
  }
}
