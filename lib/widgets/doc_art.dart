import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The Sharp Paper illustration: a document in front of coloured sheets.
class DocArt extends StatelessWidget {
  const DocArt({
    super.key,
    this.size = 190,
    this.sheets = const [Palette.orange],
    this.angle = -0.14,
  });

  final double size;
  final List<Color> sheets;
  final double angle;

  Widget _sheet(Color c, double dx, double dy, double rot) {
    return Positioned(
      left: dx * size,
      top: dy * size,
      width: 0.62 * size,
      height: 0.76 * size,
      child: Transform.rotate(
        angle: rot,
        child: Container(
          decoration: BoxDecoration(
            color: c,
            border: Border.all(color: Palette.navy, width: 3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lineH = 0.05 * size;
    final widths = [1.0, 0.82, 1.0, 0.7, 0.9];
    return SizedBox(
      width: size,
      height: size * 0.92,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < sheets.length; i++)
            _sheet(sheets[i], 0.30 + i * 0.07, 0.10 + i * 0.03, 0.16 + i * 0.09),
          Positioned(
            left: 0.08 * size,
            top: 0.04 * size,
            width: 0.62 * size,
            height: 0.78 * size,
            child: Transform.rotate(
              angle: angle,
              child: Container(
                padding: EdgeInsets.fromLTRB(0.09 * size, 0.14 * size, 0.09 * size, 0.08 * size),
                decoration: BoxDecoration(
                  color: Palette.card,
                  border: Border.all(color: Palette.navy, width: 3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final w in widths)
                          Padding(
                            padding: EdgeInsets.only(bottom: lineH * 0.62),
                            child: FractionallySizedBox(
                              widthFactor: w,
                              child: Container(
                                height: lineH,
                                decoration: BoxDecoration(
                                  color: Palette.navy,
                                  borderRadius: BorderRadius.circular(lineH),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Positioned(
                      right: -0.09 * size - 3,
                      top: -0.14 * size - 3,
                      child: Transform.rotate(
                        angle: math.pi / 2,
                        child: CustomPaint(
                          size: Size(0.17 * size, 0.17 * size),
                          painter: _FoldPainter(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, 0)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFD9D2C0));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = Palette.navy,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Larger composition used at the bottom of the Preview screen.
class PreviewArt extends StatelessWidget {
  const PreviewArt({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final h = w * 0.62;
      return SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _PreviewBackdrop()),
            ),
            Positioned(
              left: w * 0.04,
              top: 0,
              child: DocArt(
                size: w * 0.62,
                sheets: const [Palette.yellow],
                angle: -0.2,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _PreviewBackdrop extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..color = Palette.navy;

    final teal = Path()
      ..moveTo(s.width * 0.60, s.height * 0.10)
      ..lineTo(s.width + 6, s.height * 0.10)
      ..lineTo(s.width + 6, s.height * 0.95)
      ..lineTo(s.width * 0.36, s.height * 0.80)
      ..close();
    canvas.drawPath(teal, Paint()..color = Palette.teal);
    canvas.drawPath(teal, stroke);

    final orange = Path()
      ..moveTo(0, s.height * 0.30)
      ..lineTo(s.width * 0.14, s.height * 0.26)
      ..lineTo(s.width * 0.14, s.height * 0.72)
      ..lineTo(0, s.height * 0.72)
      ..close();
    canvas.drawPath(orange, Paint()..color = Palette.orange);
    canvas.drawPath(orange, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Staircase used at the bottom of the Welcome screen.
class StairBlocks extends StatelessWidget {
  const StairBlocks({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      Widget block(double l, double r, double h, Color color) => Positioned(
            left: w * l,
            width: w * (r - l) + 2,
            bottom: 0,
            height: h,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                border: Border.all(color: Palette.navy, width: 2.5),
              ),
            ),
          );
      return SizedBox(
        height: 62,
        width: w,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            block(0.10, 0.43, 14, Palette.teal),
            block(0.43, 0.70, 34, Palette.mint),
            block(0.70, 1.02, 62, Palette.blue),
          ],
        ),
      );
    });
  }
}
