import 'dart:async';

/// Runs an asynchronous task in a fixed-period loop (ported from `haveno-ts`).
class TaskLooper {
  final Future<void> Function() _fn;
  bool _isStarted = false;
  bool _isLooping = false;
  Timer? _timer;
  Completer<void>? _waitCompleter;

  /// Creates a [TaskLooper] executing [fn] on each iteration.
  TaskLooper(this._fn);

  /// Whether the looper has been started.
  bool get isStarted => _isStarted;

  /// Whether the loop body is currently active.
  bool get isLooping => _isLooping;

  /// Starts executing the loop every [period].
  ///
  /// When [targetFixedPeriod] is `true`, elapsed execution time is subtracted
  /// from the delay between iterations.
  void start(Duration period, {bool targetFixedPeriod = false}) {
    if (period <= Duration.zero) {
      throw ArgumentError.value(period, 'period', 'must be greater than zero');
    }
    if (_isStarted) return;
    _isStarted = true;
    unawaited(_runLoop(period, targetFixedPeriod));
  }

  /// Stops the task loop.
  void stop() {
    if (!_isStarted) return;
    _isStarted = false;
    _timer?.cancel();
    _timer = null;
    if (_waitCompleter != null && !_waitCompleter!.isCompleted) {
      _waitCompleter!.complete();
    }
    _waitCompleter = null;
  }

  Future<void> _runLoop(Duration period, bool targetFixedPeriod) async {
    _isLooping = true;
    try {
      while (_isStarted) {
        final sw = Stopwatch()..start();
        await _fn();
        sw.stop();
        if (!_isStarted) break;
        final delay = targetFixedPeriod ? period - sw.elapsed : period;
        if (delay > Duration.zero) {
          final completer = Completer<void>();
          _waitCompleter = completer;
          _timer = Timer(delay, () {
            if (!completer.isCompleted) completer.complete();
          });
          await completer.future;
          _timer = null;
          _waitCompleter = null;
        }
      }
    } finally {
      _isLooping = false;
    }
  }
}
