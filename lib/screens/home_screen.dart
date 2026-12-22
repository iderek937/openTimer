import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/timer_engine.dart';
import '../widgets/number_picker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.now});
  final DateTime Function()? now;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final _collapse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );
  late final _engine = TimerEngine(now: widget.now)..addListener(_alert);
  int _minutes = 10;

  void _alert() {
    if (_engine.status == TimerStatus.finished) {
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
    }
  }

  void _start(int minutes) {
    HapticFeedback.mediumImpact();
    _engine.start(Duration(minutes: minutes));
    _collapse.forward();
  }

  void _reset() {
    _engine.cancel();
    _collapse.reverse();
  }

  @override
  void dispose() {
    _engine.dispose();
    _collapse.dispose();
    super.dispose();
  }

  String _clock(int seconds) {
    String pair(int n) => n.toString().padLeft(2, '0');
    return '${pair(seconds ~/ 60)}:${pair(seconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: 1.1,
            colors: [Color(0xff292933), Color(0xff101014)],
          ),
        ),
        child: ListenableBuilder(
          listenable: _engine,
          builder: (context, _) {
            final idle = _engine.status == TimerStatus.idle;
            final seconds = _engine.secondsLeft;
            final number = seconds < 60 ? seconds : (seconds + 59) ~/ 60;
            return Stack(
              fit: StackFit.expand,
              children: [
                NumberPicker(
                  collapse: _collapse,
                  initial: _minutes,
                  onChanged: (n) => _minutes = n,
                  countdownValue: idle ? null : number,
                  onSelected: _start,
                  onDismiss: _reset,
                ),
                if (!idle)
                  Align(
                    alignment: const Alignment(0, .78),
                    child: FadeTransition(
                      opacity: _collapse,
                      child: Text(
                        _clock(seconds),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                          color: Color(0xffffefd6),
                        ),
                      ),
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
