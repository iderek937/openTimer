import 'dart:async';

import 'package:flutter/foundation.dart';

enum TimerStatus { idle, running, paused, finished }

/// Countdown logic that never counts ticks.
///
/// It stores a target timestamp and computes the remaining time from the
/// clock, so the result stays correct when the app is backgrounded or the
/// device sleeps. The periodic ticker only exists to refresh the UI.
class TimerEngine extends ChangeNotifier {
  /// [now] can be replaced in tests to control the clock.
  TimerEngine({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  Timer? _ticker;
  DateTime? _target;
  Duration _remaining = Duration.zero;
  TimerStatus _status = TimerStatus.idle;

  Duration get remaining => _remaining;
  TimerStatus get status => _status;

  /// Whole seconds left, rounded up (so 59.9 s still shows as 60).
  int get secondsLeft => (_remaining.inMilliseconds / 1000).ceil();

  void start(Duration duration) {
    _target = _now().add(duration);
    _remaining = duration;
    _status = TimerStatus.running;
    _startTicker();
    notifyListeners();
  }

  void pause() {
    if (_status != TimerStatus.running) return;
    tick();
    if (_status != TimerStatus.running) return; // it just finished
    _stopTicker();
    _status = TimerStatus.paused;
    notifyListeners();
  }

  void resume() {
    if (_status != TimerStatus.paused) return;
    _target = _now().add(_remaining);
    _status = TimerStatus.running;
    _startTicker();
    notifyListeners();
  }

  void cancel() {
    _stopTicker();
    _target = null;
    _remaining = Duration.zero;
    _status = TimerStatus.idle;
    notifyListeners();
  }

  /// Recomputes the remaining time from the clock. Called by the ticker,
  /// and can be called directly (for example from tests).
  void tick() {
    if (_status != TimerStatus.running || _target == null) return;

    final secondsBefore = secondsLeft;
    final left = _target!.difference(_now());

    if (left <= Duration.zero) {
      _remaining = Duration.zero;
      _status = TimerStatus.finished;
      _stopTicker();
      notifyListeners();
      return;
    }

    _remaining = left;
    // Only rebuild listeners when the visible second changes.
    if (secondsLeft != secondsBefore) notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => tick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}
