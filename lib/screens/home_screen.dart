import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/timer_engine.dart';
import '../widgets/number_picker.dart';

/// Two modes on one screen:
///  - picking: a scrollable list of minutes
///  - running: the chosen number stays, the others sink into the background,
///    and a countdown appears below it. Tap anywhere to go back.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    reverseDuration: const Duration(milliseconds: 550),
  );
  final TimerEngine _engine = TimerEngine();

  int _minutes = 5;
  bool _running = false;
  TimerStatus _lastStatus = TimerStatus.idle;

  @override
  void initState() {
    super.initState();
    _engine.addListener(_onEngineChanged);
  }

  @override
  void dispose() {
    _engine.removeListener(_onEngineChanged);
    _engine.dispose();
    _anim.dispose();
    super.dispose();
  }

  void _onEngineChanged() {
    // Buzz once when the countdown reaches zero.
    if (_engine.status == TimerStatus.finished &&
        _lastStatus != TimerStatus.finished) {
      HapticFeedback.heavyImpact();
    }
    _lastStatus = _engine.status;
  }

  Future<void> _start(int minutes) async {
    if (_running) return;
    setState(() {
      _minutes = minutes;
      _running = true;
    });
    await _anim.forward();
    // Start counting only once the transition finished, and only if the
    // user didn't already tap back in the meantime.
    if (!mounted || !_running) return;
    _engine.start(Duration(minutes: minutes));
  }

  void _stop() {
    if (!_running) return;
    _engine.cancel();
    setState(() => _running = false);
    _anim.reverse();
  }

  String _format(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;

            return Stack(
              children: [
                // The scroller. Not touchable while a countdown is running.
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: _running,
                    child: NumberPicker(
                      collapse: _anim,
                      min: 1,
                      max: 60,
                      initial: _minutes,
                      onSelected: _start,
                    ),
                  ),
                ),

                // The countdown, below the selected number. It fades and
                // slides in during the last part of the transition.
                Positioned(
                  left: 0,
                  right: 0,
                  top: height * 0.68,
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _anim,
                      builder: (context, child) {
                        final t = const Interval(
                          0.6,
                          1.0,
                          curve: Curves.easeOut,
                        ).transform(_anim.value);
                        return Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset(0, (1 - t) * 24),
                            child: child,
                          ),
                        );
                      },
                      child: ListenableBuilder(
                        listenable: _engine,
                        builder: (context, _) {
                          final seconds = _engine.status == TimerStatus.idle
                              ? _minutes * 60
                              : _engine.secondsLeft;
                          return Text(
                            _format(seconds),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w300,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Hint text.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 16,
                  child: IgnorePointer(
                    child: Text(
                      _running
                          ? 'tap anywhere to stop'
                          : 'minutes · tap the number to start',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),

                // While running, a tap anywhere goes back to the scroller.
                if (_running)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _stop,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
