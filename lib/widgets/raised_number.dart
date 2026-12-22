import 'package:material_ui/material_ui.dart';

/// A warm enamel face with a stepped orange extrusion in glyph coordinates.
class RaisedNumber extends StatelessWidget {
  const RaisedNumber({
    super.key,
    required this.number,
    required this.digitWidth,
    required this.height,
  });
  final int number;
  final double digitWidth;
  final double height;

  static final _depth = [
    const Shadow(color: Colors.black87, offset: Offset(3, 9), blurRadius: 7),
    for (var i = 12; i >= 1; i--)
      Shadow(
        offset: Offset(i * .29, i * .42),
        color: Color.lerp(
          const Color(0xffff994d),
          const Color(0xffbd3514),
          i / 12,
        )!,
      ),
    const Shadow(color: Color(0xfffffcf4), offset: Offset(0, -.45)),
  ];

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: digitWidth * '$number'.length,
        height: height,
        child: FittedBox(
          fit: BoxFit.fill,
          child: Text(
            '$number',
            textScaler: TextScaler.noScaling,
            softWrap: false,
            style: TextStyle(
              fontSize: 100,
              height: 1,
              fontWeight: FontWeight.w900,
              color: const Color(0xffffefd6),
              shadows: _depth,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
