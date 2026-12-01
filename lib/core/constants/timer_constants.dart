// A class holding only constant values, so we never scatter
// "magic numbers" through the code.
class TimerConstants {
  TimerConstants._();

  static const int minMinute = 1;
  static const int maxMinute = 60;
  static const int defaultMinute = 10; // which number is centered at start

  // Font size relative to the available space.
  static const double fontHeight = 0.38; // of scroller's height
  static const double fontWidth = 0.50; // of scroller's width

  static const double digitHeightFactor = 0.72; // roughly 72% of its font size
  static const double neighborOpacity =
      0.25; // SIZE is never changed only the opacity  to look fading

  static const double digitalVerticalStretch =
      2.0; // To make the numbers stretch in the scroller
}
