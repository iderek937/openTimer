import 'package:material_ui/material_ui.dart';

// "Physics" decides how a scroll view behaves when you lift your finger.
// This one makes the list glide a little and then SNAP so that a number
// sits exactly in the center.
class SnapScrollPhysics extends ScrollPhysics {
  const SnapScrollPhysics({super.parent, required this.itemExtent});

  // Height of one number's slot.
  final double itemExtent;

  // Flutter requires this so the physics can be combined with others.
  @override
  SnapScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SnapScrollPhysics(
      parent: buildParent(ancestor),
      itemExtent: itemExtent,
    );
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // If we are already beyond the ends, let Flutter's default handle it.
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }

    final tolerance = toleranceFor(position);

    // Guess where the fling would end (current spot + a bit of momentum),
    // then round to the nearest number slot.
    final projected = position.pixels + velocity * 0.25;
    final target = ((projected / itemExtent).round() * itemExtent)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();

    // Smoothly spring to that target.
    if ((target - position.pixels).abs() > tolerance.distance) {
      return ScrollSpringSimulation(
        spring,
        position.pixels,
        target,
        velocity,
        tolerance: tolerance,
      );
    }
    return null;
  }

  // We handle snapping ourselves.
  @override
  bool get allowImplicitScrolling => false;
}
