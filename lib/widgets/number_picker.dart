import 'dart:math' as math;
import 'dart:ui' show FontFeature, PointerDeviceKind;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A vertically scrolling list of big, tall numbers that snaps so one
/// number is always centered. The centered number fills roughly
/// [viewportFraction] of the picker's height; neighbors peek in above and
/// below, smaller and faded.
///
/// - Swipe/drag to scroll (touch, mouse, trackpad, stylus).
/// - Mouse wheel scrolls one number at a time on desktop.
/// - Tapping a side number scrolls it to the center.
/// - Tapping the centered number calls [onSelected].
///
/// Pass a [collapse] animation (0 to 1) to play the "start" transition:
/// at 0 the list is fully visible, at 1 every number except the selected
/// one has shrunk into the background and disappeared, and the selected
/// number has risen and shrunk a little to make room for a timer below it.
/// Run the animation backwards to bring the list back.
///
/// The picker fills the space its parent gives it.
class NumberPicker extends StatefulWidget {
  const NumberPicker({
    super.key,
    required this.onSelected,
    this.onChanged,
    this.collapse,
    this.min = 1,
    this.max = 60,
    this.initial = 5,
    this.viewportFraction = 0.6,
  }) : assert(max >= min),
       assert(initial >= min && initial <= max);

  /// Called when the user taps the centered number.
  final ValueChanged<int> onSelected;

  /// Called whenever a different number settles in the center.
  final ValueChanged<int>? onChanged;

  /// 0 = list visible, 1 = collapsed to the selected number.
  final Animation<double>? collapse;

  final int min;
  final int max;
  final int initial;

  /// Fraction of the picker's height the centered number occupies.
  final double viewportFraction;

  @override
  State<NumberPicker> createState() => _NumberPickerState();
}

class _NumberPickerState extends State<NumberPicker> {
  late final PageController _controller;
  late int _currentIndex;

  /// Digits are drawn inside a box taller than the visible glyph (line
  /// spacing above and below). This is roughly how much of the box height a
  /// digit actually covers.
  static const double _glyphFill = 0.72;

  /// How far the selected number rises when collapsed (fraction of height).
  static const double _riseFraction = 0.14;

  /// How much the selected number shrinks when collapsed.
  static const double _collapsedShrink = 0.2;

  int get _count => widget.max - widget.min + 1;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initial - widget.min;
    _controller = PageController(
      initialPage: _currentIndex,
      viewportFraction: widget.viewportFraction,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    final target = index.clamp(0, _count - 1);
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPageChanged(int index) {
    if (index == _currentIndex) return;
    _currentIndex = index;
    HapticFeedback.selectionClick();
    widget.onChanged?.call(widget.min + index);
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (e) {
      final scroll = e as PointerScrollEvent;
      final delta = scroll.scrollDelta.dy;
      if (delta == 0) return;
      _goTo(_currentIndex + (delta > 0 ? 1 : -1));
    });
  }

  /// Current (possibly fractional) page, safe to read before first layout.
  double get _page {
    if (_controller.hasClients && _controller.position.haveDimensions) {
      return _controller.page ?? _currentIndex.toDouble();
    }
    return _currentIndex.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final slotHeight = height * widget.viewportFraction;
        final maxDigits = widget.max.toString().length;

        // Width of one digit cell: limited by screen width and by a sane
        // aspect ratio so wide desktop windows don't make fat digits.
        final digitWidth = math.min(
          constraints.maxWidth * 0.9 / maxDigits,
          slotHeight * 0.45,
        );
        // Box height so the visible glyph is about one slot tall.
        final boxHeight = slotHeight / _glyphFill;

        return Listener(
          onPointerSignal: _onPointerSignal,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.stylus,
              },
            ),
            child: PageView.builder(
              scrollDirection: Axis.vertical,
              controller: _controller,
              itemCount: _count,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final value = widget.min + index;
                final digits = '$value'.length;

                return AnimatedBuilder(
                  animation: Listenable.merge([_controller, widget.collapse]),
                  builder: (context, _) {
                    final page = _page;

                    // Normal scrolling look: 0 = centered, 1 = a slot away.
                    final distance = math.min((page - index).abs(), 1.0);
                    final focus = 1.0 - distance;
                    var scale = 0.7 + 0.3 * focus;
                    var opacity = 0.2 + 0.8 * focus;
                    var dy = 0.0;

                    // Collapse transition (start of the countdown).
                    final c = (widget.collapse?.value ?? 0.0).clamp(0.0, 1.0);
                    if (c > 0) {
                      if (index == _currentIndex) {
                        // The selected number rises and shrinks a little,
                        // starting after the others have begun to vanish.
                        final rise = Curves.easeOutCubic.transform(
                          ((c - 0.3) / 0.7).clamp(0.0, 1.0),
                        );
                        dy = -rise * height * _riseFraction;
                        scale *= 1 - _collapsedShrink * rise;
                      } else {
                        // Others shrink toward the selected number and fade,
                        // as if sinking into the background.
                        final away = Curves.easeIn.transform(
                          (c / 0.6).clamp(0.0, 1.0),
                        );
                        opacity *= 1 - away;
                        scale *= 1 - 0.6 * away;
                        dy = -(index - page) * slotHeight * 0.7 * away;
                      }
                    }

                    return Semantics(
                      button: true,
                      label: '$value minutes',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (index == _currentIndex) {
                            widget.onSelected(value);
                          } else {
                            _goTo(index);
                          }
                        },
                        // The digits are taller than their slot, so let them
                        // overflow it instead of being clipped or squeezed.
                        child: OverflowBox(
                          minWidth: 0,
                          minHeight: 0,
                          maxWidth: double.infinity,
                          maxHeight: double.infinity,
                          child: Transform.translate(
                            offset: Offset(0, dy),
                            child: Opacity(
                              opacity: opacity.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: scale,
                                child: SizedBox(
                                  width: digitWidth * digits,
                                  height: boxHeight,
                                  // BoxFit.fill stretches the glyphs to make
                                  // them tall and narrow.
                                  child: FittedBox(
                                    fit: BoxFit.fill,
                                    child: Text(
                                      '$value',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 100,
                                        height: 1.0,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}
