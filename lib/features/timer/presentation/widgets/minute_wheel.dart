import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:opentimer/features/timer/digit_styles/digit_style.dart';
import 'package:opentimer/core/constants/timer_constants.dart';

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
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(
        initialItem: widget.initialMinute - TimerConstants.minMinute,
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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

        return ListWheelScrollView.useDelegate(
          controller: _controller,
          itemExtent: itemExtent,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: TimerConstants.maxMinute - TimerConstants.minMinute + 1,
            builder: (context, index) {
              final minute = index + TimerConstants.minMinute;

              return Center(
                child: widget.digitStyle.build(
                  context,
                  fontSize: fontSize,
                  text: minute.toString(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
