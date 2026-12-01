import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:opentimer/features/timer/digit_styles/digit_style.dart';
import 'package:opentimer/core/constants/timer_constants.dart';
import 'package:opentimer/core/scroll/snap_scroll_physics.dart';

class MinuteWheel extends StatefulWidget {
  const MinuteWheel({
    super.key,
    required this.digitStyle,
    this.initialMinute = TimerConstants.defaultMinute,
    this.onMinuteChanged,
  });

  final DigitStyle digitStyle;
  final int initialMinute;

  final ValueChanged<int>? onMinuteChanged;

  @override
  State<MinuteWheel> createState() => _MinuteWheelState();
}

class _MinuteWheelState extends State<MinuteWheel> {
  late int _selectedMinute = widget.initialMinute;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final width = constraints.maxWidth;

        final fontSize = math.min(
          height * TimerConstants.fontHeight,
          width * TimerConstants.fontWidth,
        );

        final digitHeight = fontSize * TimerConstants.digitHeightFactor;

        final itemExtent = height / 2 + digitHeight / 4;

        return _FlatMinuteList(
          key: ValueKey(itemExtent),
          digitStyle: widget.digitStyle,
          itemExtent: itemExtent,
          fontSize: fontSize,
          viewportHeight: height,
          initialMinute: _selectedMinute,
          onChanged: (minute) {
            _selectedMinute = minute;
            widget.onMinuteChanged?.call(minute);
          },
        );
      },
    );
  }
}

class _FlatMinuteList extends StatefulWidget {
  const _FlatMinuteList({
    super.key,
    required this.digitStyle,
    required this.itemExtent,
    required this.fontSize,
    required this.viewportHeight,
    required this.initialMinute,
    required this.onChanged,
  });

  final DigitStyle digitStyle;
  final double itemExtent;
  final double fontSize;
  final double viewportHeight;
  final int initialMinute;
  final ValueChanged<int> onChanged;

  @override
  State<_FlatMinuteList> createState() => _FlatMinuteListState();
}

class _FlatMinuteListState extends State<_FlatMinuteList> {
  static const int _count =
      TimerConstants.maxMinute - TimerConstants.minMinute + 1;

  late final double _initialOffset =
      (widget.initialMinute - TimerConstants.minMinute) * widget.itemExtent;

  late final ScrollController _controller = ScrollController(
    initialScrollOffset: _initialOffset,
  );

  late int _lastIndex = widget.initialMinute - TimerConstants.minMinute;

  @override
  void initState() {
    super.initState();
    // Called every time the list scrolls.
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    // Which number is closest to the center right now?
    final index = (_controller.offset / widget.itemExtent).round().clamp(
      0,
      _count - 1,
    );

    if (index != _lastIndex) {
      _lastIndex = index;
      HapticFeedback.selectionClick(); // small vibration tick
      widget.onChanged(index + TimerConstants.minMinute);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Empty space above the first and below the last number, so that
    // number 1 and number 60 can also reach the center.
    final edgePadding = (widget.viewportHeight - widget.itemExtent) / 2;

    return ListView.builder(
      controller: _controller,

      physics: SnapScrollPhysics(itemExtent: widget.itemExtent),
      // Every item has exactly this height: this is what makes it flat.
      itemExtent: widget.itemExtent,
      padding: EdgeInsets.symmetric(vertical: edgePadding),
      itemCount: _count,
      itemBuilder: (context, index) {
        final minute = index + TimerConstants.minMinute;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final offset = _controller.hasClients
                ? _controller.offset
                : _initialOffset;

            // 0 = this item is in the center, 1 = one slot away or more.
            final distance = (offset / widget.itemExtent - index).abs().clamp(
              0.0,
              1.0,
            );

            // Blend from full opacity (center) to neighborOpacity.
            final opacity =
                1.0 -
                (1.0 - TimerConstants.neighborOpacity) * distance.toDouble();

            return Opacity(opacity: opacity, child: child);
          },
          // "child" is built once and reused, so it's efficient.
          child: Center(
            child: Transform.scale(
              scaleX: 1.0,
              scaleY: TimerConstants.digitalVerticalStretch,
              child: widget.digitStyle.build(
                context,
                text: minute.toString(),
                fontSize: widget.fontSize,
              ),
            ),
          ),
        );
      },
    );
  }
}
