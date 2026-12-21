import 'dart:math';
import 'package:flutter/material.dart';

class RingTowerSidePainter extends CustomPainter {
  final List<int> rings;
  RingTowerSidePainter({required this.rings});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 7, 12, 14, size.height - 24),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(14, size.height - 16, size.width - 28, 12),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF92400E),
    );

    final count = rings.length;
    final ringH = (size.height - 40) / count;
    for (int i = 0; i < count; i++) {
      final w = (size.width - 24) * (1 - i * (0.65 / count));
      final bottomY = size.height - 18 - i * ringH;
      final rect = Rect.fromLTWH(cx - w / 2, bottomY - ringH + 2, w, ringH - 3);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(ringH / 2));
      canvas.drawRRect(rrect, Paint()..color = Color(rings[i]));
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = const Color(0xFF1E1B4B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class RingTowerTopPainter extends CustomPainter {
  final List<int> rings;
  RingTowerTopPainter({required this.rings});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = min(size.width, size.height) * 0.46;
    for (int i = 0; i < rings.length; i++) {
      final r = maxR * (1 - i * (0.72 / rings.length));
      canvas.drawCircle(c, r, Paint()..color = Color(rings[i]));
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    canvas.drawCircle(c, maxR * 0.12, Paint()..color = const Color(0xFF78350F));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CubeStackCountPainter extends CustomPainter {
  final List<int> heights;
  final Color baseColor;
  CubeStackCountPainter({required this.heights, required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final topC = baseColor;
    final leftC = Color.lerp(baseColor, Colors.black, 0.22)!;
    final rightC = Color.lerp(baseColor, Colors.black, 0.40)!;
    final stroke = Paint()
      ..color = const Color(0xFF1E1B4B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    const dx = 16.0, dy = 9.0, h = 16.0;
    final originX = size.width / 2;
    final originY = size.height * 0.50;

    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final stack = heights[r * 3 + c];
        for (int z = 0; z < stack; z++) {
          final cx = originX + (c - r) * dx;
          final cy = originY + (c + r) * dy - z * h;

          final topP = Path()
            ..moveTo(cx, cy - dy)
            ..lineTo(cx + dx, cy)
            ..lineTo(cx, cy + dy)
            ..lineTo(cx - dx, cy)
            ..close();
          final leftP = Path()
            ..moveTo(cx - dx, cy)
            ..lineTo(cx, cy + dy)
            ..lineTo(cx, cy + dy + h)
            ..lineTo(cx - dx, cy + h)
            ..close();
          final rightP = Path()
            ..moveTo(cx + dx, cy)
            ..lineTo(cx, cy + dy)
            ..lineTo(cx, cy + dy + h)
            ..lineTo(cx + dx, cy + h)
            ..close();

          canvas.drawPath(leftP, Paint()..color = leftC);
          canvas.drawPath(rightP, Paint()..color = rightC);
          canvas.drawPath(topP, Paint()..color = topC);
          canvas.drawPath(topP, stroke);
          canvas.drawPath(leftP, stroke);
          canvas.drawPath(rightP, stroke);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ShadowScenePainter extends CustomPainter {
  final int scene;
  final List<int>? colors;
  final List<int> mask;
  final bool isShadow;

  ShadowScenePainter({
    required this.scene,
    this.colors,
    required this.mask,
    required this.isShadow,
  });

  Color _fill(int idx) {
    if (isShadow) return mask[idx] == 1 ? const Color(0xFF0F172A) : Colors.white;
    return Color(colors![idx]);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isShadow ? 1.2 : 1.8;

    void drawRectPart(int idx, Rect r, {double rad = 6}) {
      final rr = RRect.fromRectAndRadius(r, Radius.circular(rad));
      canvas.drawRRect(rr, Paint()..color = _fill(idx));
      canvas.drawRRect(rr, stroke);
    }

    void drawCirclePart(int idx, Offset c, double rad) {
      canvas.drawCircle(c, rad, Paint()..color = _fill(idx));
      canvas.drawCircle(c, rad, stroke);
    }

    void drawPathPart(int idx, Path p) {
      canvas.drawPath(p, Paint()..color = _fill(idx));
      canvas.drawPath(p, stroke);
    }

    final w = size.width;
    final h = size.height;

    if (scene == 0) {
      final xs = [0.16, 0.38, 0.62, 0.84];
      for (int i = 0; i < 4; i++) {
        drawRectPart(i, Rect.fromLTWH(w * xs[i] - w * 0.07, h * 0.14, w * 0.14, h * 0.72), rad: 10);
      }
      drawRectPart(4, Rect.fromLTWH(w * 0.13, h * 0.36, w * 0.36, h * 0.24), rad: 12);
      drawRectPart(5, Rect.fromLTWH(w * 0.51, h * 0.36, w * 0.36, h * 0.24), rad: 12);
      drawCirclePart(6, Offset(w * 0.21, h * 0.48), h * 0.09);
      drawCirclePart(7, Offset(w * 0.79, h * 0.48), h * 0.09);
    } else if (scene == 1) {
      final nose = Path()
        ..moveTo(w * 0.5, h * 0.06)
        ..lineTo(w * 0.64, h * 0.32)
        ..lineTo(w * 0.36, h * 0.32)
        ..close();
      drawPathPart(0, nose);
      drawRectPart(1, Rect.fromLTWH(w * 0.36, h * 0.32, w * 0.28, h * 0.46), rad: 4);
      final leftFin = Path()
        ..moveTo(w * 0.36, h * 0.50)
        ..lineTo(w * 0.20, h * 0.78)
        ..lineTo(w * 0.36, h * 0.78)
        ..close();
      final rightFin = Path()
        ..moveTo(w * 0.64, h * 0.50)
        ..lineTo(w * 0.80, h * 0.78)
        ..lineTo(w * 0.64, h * 0.78)
        ..close();
      drawPathPart(2, leftFin);
      drawPathPart(3, rightFin);
      drawCirclePart(4, Offset(w * 0.50, h * 0.46), h * 0.09);
      drawCirclePart(5, Offset(w * 0.50, h * 0.66), h * 0.07);
      drawRectPart(6, Rect.fromLTWH(w * 0.40, h * 0.78, w * 0.08, h * 0.15), rad: 4);
      drawRectPart(7, Rect.fromLTWH(w * 0.52, h * 0.78, w * 0.08, h * 0.15), rad: 4);
    } else if (scene == 2) {
      drawRectPart(0, Rect.fromLTWH(w * 0.34, h * 0.10, w * 0.32, h * 0.26), rad: 8);
      drawCirclePart(1, Offset(w * 0.43, h * 0.22), h * 0.05);
      drawCirclePart(2, Offset(w * 0.57, h * 0.22), h * 0.05);
      drawRectPart(3, Rect.fromLTWH(w * 0.30, h * 0.38, w * 0.40, h * 0.36), rad: 8);
      drawRectPart(4, Rect.fromLTWH(w * 0.16, h * 0.42, w * 0.12, h * 0.28), rad: 6);
      drawRectPart(5, Rect.fromLTWH(w * 0.72, h * 0.42, w * 0.12, h * 0.28), rad: 6);
      drawRectPart(6, Rect.fromLTWH(w * 0.35, h * 0.76, w * 0.11, h * 0.18), rad: 4);
      drawRectPart(7, Rect.fromLTWH(w * 0.54, h * 0.76, w * 0.11, h * 0.18), rad: 4);
    } else if (scene == 3) {
      drawRectPart(0, Rect.fromLTWH(w * 0.16, h * 0.26, w * 0.18, h * 0.64), rad: 3);
      drawRectPart(1, Rect.fromLTWH(w * 0.66, h * 0.26, w * 0.18, h * 0.64), rad: 3);
      drawRectPart(2, Rect.fromLTWH(w * 0.34, h * 0.42, w * 0.32, h * 0.48), rad: 3);
      final roofL = Path()
        ..moveTo(w * 0.25, h * 0.08)
        ..lineTo(w * 0.35, h * 0.26)
        ..lineTo(w * 0.15, h * 0.26)
        ..close();
      final roofR = Path()
        ..moveTo(w * 0.75, h * 0.08)
        ..lineTo(w * 0.85, h * 0.26)
        ..lineTo(w * 0.65, h * 0.26)
        ..close();
      drawPathPart(3, roofL);
      drawPathPart(4, roofR);
      drawRectPart(5, Rect.fromLTWH(w * 0.44, h * 0.64, w * 0.12, h * 0.26), rad: 8);
      drawCirclePart(6, Offset(w * 0.25, h * 0.46), h * 0.06);
      drawCirclePart(7, Offset(w * 0.75, h * 0.46), h * 0.06);
    } else if (scene == 4) {
      final hull = Path()
        ..moveTo(w * 0.14, h * 0.68)
        ..lineTo(w * 0.86, h * 0.68)
        ..lineTo(w * 0.74, h * 0.88)
        ..lineTo(w * 0.26, h * 0.88)
        ..close();
      drawPathPart(0, hull);
      drawRectPart(1, Rect.fromLTWH(w * 0.47, h * 0.14, w * 0.06, h * 0.54), rad: 2);
      final sailL = Path()
        ..moveTo(w * 0.47, h * 0.18)
        ..lineTo(w * 0.24, h * 0.60)
        ..lineTo(w * 0.47, h * 0.60)
        ..close();
      final sailR = Path()
        ..moveTo(w * 0.53, h * 0.26)
        ..lineTo(w * 0.76, h * 0.60)
        ..lineTo(w * 0.53, h * 0.60)
        ..close();
      drawPathPart(2, sailL);
      drawPathPart(3, sailR);
      drawCirclePart(4, Offset(w * 0.36, h * 0.78), h * 0.05);
      drawCirclePart(5, Offset(w * 0.50, h * 0.78), h * 0.05);
      drawCirclePart(6, Offset(w * 0.64, h * 0.78), h * 0.05);
      drawRectPart(7, Rect.fromLTWH(w * 0.38, h * 0.56, w * 0.24, h * 0.12), rad: 4);
    } else if (scene == 5) {
      drawRectPart(0, Rect.fromLTWH(w * 0.14, h * 0.44, w * 0.72, h * 0.14), rad: 7);
      final wingTop = Path()
        ..moveTo(w * 0.36, h * 0.44)
        ..lineTo(w * 0.56, h * 0.14)
        ..lineTo(w * 0.68, h * 0.44)
        ..close();
      final wingBot = Path()
        ..moveTo(w * 0.36, h * 0.58)
        ..lineTo(w * 0.56, h * 0.88)
        ..lineTo(w * 0.68, h * 0.58)
        ..close();
      drawPathPart(1, wingTop);
      drawPathPart(2, wingBot);
      final tail = Path()
        ..moveTo(w * 0.14, h * 0.44)
        ..lineTo(w * 0.24, h * 0.22)
        ..lineTo(w * 0.30, h * 0.44)
        ..close();
      drawPathPart(3, tail);
      drawCirclePart(4, Offset(w * 0.44, h * 0.51), h * 0.045);
      drawCirclePart(5, Offset(w * 0.56, h * 0.51), h * 0.045);
      drawCirclePart(6, Offset(w * 0.68, h * 0.51), h * 0.045);
      drawRectPart(7, Rect.fromLTWH(w * 0.78, h * 0.46, w * 0.10, h * 0.10), rad: 4);
    } else if (scene == 6) {
      drawRectPart(0, Rect.fromLTWH(w * 0.16, h * 0.46, w * 0.40, h * 0.42), rad: 4);
      final roof = Path()
        ..moveTo(w * 0.12, h * 0.46)
        ..lineTo(w * 0.36, h * 0.20)
        ..lineTo(w * 0.60, h * 0.46)
        ..close();
      drawPathPart(1, roof);
      drawRectPart(2, Rect.fromLTWH(w * 0.31, h * 0.62, w * 0.10, h * 0.26), rad: 3);
      drawRectPart(3, Rect.fromLTWH(w * 0.19, h * 0.54, w * 0.09, h * 0.10), rad: 2);
      drawRectPart(4, Rect.fromLTWH(w * 0.44, h * 0.54, w * 0.09, h * 0.10), rad: 2);
      drawRectPart(5, Rect.fromLTWH(w * 0.75, h * 0.58, w * 0.08, h * 0.30), rad: 3);
      drawCirclePart(6, Offset(w * 0.79, h * 0.44), h * 0.16);
      drawCirclePart(7, Offset(w * 0.46, h * 0.28), h * 0.05);
    } else {
      drawRectPart(0, Rect.fromLTWH(w * 0.46, h * 0.22, w * 0.08, h * 0.58), rad: 4);
      drawCirclePart(1, Offset(w * 0.31, h * 0.38), h * 0.16);
      drawCirclePart(2, Offset(w * 0.69, h * 0.38), h * 0.16);
      drawCirclePart(3, Offset(w * 0.34, h * 0.66), h * 0.12);
      drawCirclePart(4, Offset(w * 0.66, h * 0.66), h * 0.12);
      drawCirclePart(5, Offset(w * 0.31, h * 0.38), h * 0.06);
      drawCirclePart(6, Offset(w * 0.69, h * 0.38), h * 0.06);
      drawCirclePart(7, Offset(w * 0.50, h * 0.18), h * 0.06);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

void drawBasicShape(
  Canvas canvas,
  int shape,
  Offset center,
  double radius,
  Color fill, {
  Color? strokeColor,
  double strokeWidth = 1.6,
}) {
  final paint = Paint()..color = fill;
  final stroke = strokeColor == null
      ? null
      : (Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth);

  if (shape == 0) {
    final rr = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: radius * 1.8, height: radius * 1.8),
      Radius.circular(radius * 0.22),
    );
    canvas.drawRRect(rr, paint);
    if (stroke != null) canvas.drawRRect(rr, stroke);
  } else if (shape == 1) {
    canvas.drawCircle(center, radius * 0.92, paint);
    if (stroke != null) canvas.drawCircle(center, radius * 0.92, stroke);
  } else if (shape == 2) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final a = -pi / 2 + i * pi / 5;
      final p = Offset(center.dx + cos(a) * r, center.dy + sin(a) * r);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
    if (stroke != null) canvas.drawPath(path, stroke);
  } else {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius * 0.95, center.dy + radius * 0.8)
      ..lineTo(center.dx - radius * 0.95, center.dy + radius * 0.8)
      ..close();
    canvas.drawPath(path, paint);
    if (stroke != null) canvas.drawPath(path, stroke);
  }
}

class InnerOuterShapePainter extends CustomPainter {
  final int outer;
  final int inner;
  final Color innerColor;
  InnerOuterShapePainter({required this.outer, required this.inner, required this.innerColor});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = min(size.width, size.height) * 0.42;
    drawBasicShape(canvas, outer, c, r, const Color(0xFFEDE9FE), strokeColor: const Color(0xFF475569), strokeWidth: 1.8);
    drawBasicShape(canvas, inner, c, r * 0.46, innerColor, strokeColor: const Color(0xFF475569), strokeWidth: 1.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ShapeCountPainter extends CustomPainter {
  final int count;
  final int shape;
  final Color color;
  ShapeCountPainter({required this.count, required this.shape, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cols = count <= 4 ? 2 : 3;
    final rows = (count / cols).ceil();
    final cw = size.width / cols;
    final ch = size.height / rows;
    final r = min(cw, ch) * 0.34;
    for (int i = 0; i < count; i++) {
      final c = Offset((i % cols + 0.5) * cw, (i ~/ cols + 0.5) * ch);
      drawBasicShape(canvas, shape, c, r, color, strokeColor: const Color(0xFF1E293B), strokeWidth: 1.2);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class OverlayShapePainter extends CustomPainter {
  final int bg;
  final Color bgColor;
  final int fg;
  final Color fgColor;

  OverlayShapePainter({required this.bg, required this.bgColor, required this.fg, required this.fgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = min(size.width, size.height) * 0.40;
    if (bg >= 0) drawBasicShape(canvas, bg, c, r, bgColor);
    if (fg >= 0) drawBasicShape(canvas, fg, c, r * 0.88, fgColor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ArrowDirectionPainter extends CustomPainter {
  final int deg;
  final Color color;
  ArrowDirectionPainter({required this.deg, this.color = const Color(0xFF14B8A6)});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(deg * pi / 180);
    final s = min(size.width, size.height) * 0.38;
    final path = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.72, -s * 0.15)
      ..lineTo(s * 0.28, -s * 0.15)
      ..lineTo(s * 0.28, s * 0.9)
      ..lineTo(-s * 0.28, s * 0.9)
      ..lineTo(-s * 0.28, -s * 0.15)
      ..lineTo(-s * 0.72, -s * 0.15)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class FrameShapePainter extends CustomPainter {
  final int shape;
  final Color color;
  final bool framed;
  FrameShapePainter({required this.shape, required this.color, required this.framed});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    if (framed) {
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: size.width * 0.78, height: size.height * 0.78),
        const Radius.circular(8),
      );
      canvas.drawRRect(rr, Paint()..color = const Color(0xFFF3E8FF));
      canvas.drawRRect(
        rr,
        Paint()
          ..color = const Color(0xFF475569)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    drawBasicShape(
      canvas,
      shape,
      c,
      min(size.width, size.height) * 0.24,
      color,
      strokeColor: const Color(0xFF1E293B),
      strokeWidth: 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class RotatingLShapePainter extends CustomPainter {
  final int shapeType;
  final int deg;
  final Color color;
  RotatingLShapePainter({required this.shapeType, required this.deg, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(deg * pi / 180);
    final s = min(size.width, size.height) * 0.36;

    final Path path;
    final Offset dotPos;
    if (shapeType == 0) {
      path = Path()
        ..moveTo(-s, -s)
        ..lineTo(-s * 0.2, -s)
        ..lineTo(-s * 0.2, s * 0.2)
        ..lineTo(s, s * 0.2)
        ..lineTo(s, s)
        ..lineTo(-s, s)
        ..close();
      dotPos = Offset(-s * 0.6, -s * 0.6);
    } else if (shapeType == 1) {
      path = Path()
        ..moveTo(-s, -s)
        ..lineTo(s, 0)
        ..lineTo(s * 0.2, s)
        ..lineTo(-s, s)
        ..close();
      dotPos = Offset(-s * 0.65, -s * 0.55);
    } else {
      path = Path()
        ..moveTo(-s, -s)
        ..lineTo(s, -s)
        ..lineTo(s, -s * 0.25)
        ..lineTo(s * 0.3, -s * 0.25)
        ..lineTo(s * 0.3, s)
        ..lineTo(-s * 0.3, s)
        ..lineTo(-s * 0.3, -s * 0.25)
        ..lineTo(-s, -s * 0.25)
        ..close();
      dotPos = Offset(0, s * 0.62);
    }

    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    canvas.drawCircle(dotPos, s * 0.22, Paint()..color = Colors.white);
    canvas.drawCircle(dotPos, s * 0.16, Paint()..color = const Color(0xFFEF4444));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class Grid3x3CellsPainter extends CustomPainter {
  final List<int> cells;
  final Color color;
  Grid3x3CellsPainter({required this.cells, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / 3;
    final ch = size.height / 3;
    final border = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (int i = 0; i < 9; i++) {
      final r = Rect.fromLTWH((i % 3) * cw, (i ~/ 3) * ch, cw, ch);
      canvas.drawRect(r, Paint()..color = cells.contains(i) ? color : Colors.white);
      canvas.drawRect(r, border);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MemoryGridPainter extends CustomPainter {
  final int gridSize;
  final bool useTriangles;
  final List<int> cells;
  final List<int> corners;

  MemoryGridPainter({
    required this.gridSize,
    required this.useTriangles,
    required this.cells,
    required this.corners,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / gridSize;
    final cellH = size.height / gridSize;
    final border = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = gridSize > 4 ? 1.0 : 1.4;

    for (int i = 0; i < gridSize * gridSize; i++) {
      final r = i ~/ gridSize;
      final c = i % gridSize;
      final rect = Rect.fromLTWH(c * cellW, r * cellH, cellW, cellH);

      final idx = cells.indexOf(i);
      if (!useTriangles) {
        final rr = RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(5));
        canvas.drawRRect(
          rr,
          Paint()..color = idx >= 0 ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
        );
      } else {
        canvas.drawRect(rect, Paint()..color = Colors.white);
        if (idx >= 0) {
          final corner = corners[idx];
          final p = Path();
          if (corner == 0) {
            p..moveTo(rect.left, rect.top)..lineTo(rect.right, rect.top)..lineTo(rect.left, rect.bottom)..close();
          } else if (corner == 1) {
            p..moveTo(rect.left, rect.top)..lineTo(rect.right, rect.top)..lineTo(rect.right, rect.bottom)..close();
          } else if (corner == 2) {
            p..moveTo(rect.left, rect.top)..lineTo(rect.right, rect.bottom)..lineTo(rect.left, rect.bottom)..close();
          } else {
            p..moveTo(rect.right, rect.top)..lineTo(rect.right, rect.bottom)..lineTo(rect.left, rect.bottom)..close();
          }
          canvas.drawPath(p, Paint()..color = const Color(0xFF8B5CF6));
        }
        canvas.drawRect(rect, border);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class SingleIsoCube extends StatelessWidget {
  final Color top;
  final Color left;
  final Color right;
  final bool askLeft;
  const SingleIsoCube({
    super.key,
    required this.top,
    required this.left,
    required this.right,
    required this.askLeft,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 68,
      child: CustomPaint(
        painter: _SingleIsoCubePainter(top: top, left: left, right: right, askLeft: askLeft),
      ),
    );
  }
}

class _SingleIsoCubePainter extends CustomPainter {
  final Color top;
  final Color left;
  final Color right;
  final bool askLeft;
  _SingleIsoCubePainter({
    required this.top,
    required this.left,
    required this.right,
    required this.askLeft,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const dx = 22.0, dy = 12.0, h = 24.0;
    final topP = Path()..moveTo(cx, cy - dy * 2)..lineTo(cx + dx, cy - dy)..lineTo(cx, cy)..lineTo(cx - dx, cy - dy)..close();
    final leftP = Path()..moveTo(cx - dx, cy - dy)..lineTo(cx, cy)..lineTo(cx, cy + h)..lineTo(cx - dx, cy - dy + h)..close();
    final rightP = Path()..moveTo(cx + dx, cy - dy)..lineTo(cx, cy)..lineTo(cx, cy + h)..lineTo(cx + dx, cy - dy + h)..close();
    canvas.drawPath(topP, Paint()..color = top);
    canvas.drawPath(leftP, Paint()..color = left);
    canvas.drawPath(rightP, Paint()..color = right);
    final stroke = Paint()..color = const Color(0xFF1E1B4B)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawPath(topP, stroke);
    canvas.drawPath(leftP, stroke);
    canvas.drawPath(rightP, stroke);

    if (askLeft) {
      final tp = TextPainter(
        text: const TextSpan(
          text: '?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - dx * 0.62, cy + 1));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class IsoCubeBlockPainter extends CustomPainter {
  final List<int> grid;
  final List<int>? heights;
  final int sizeGrid;
  IsoCubeBlockPainter({required this.grid, this.heights, this.sizeGrid = 2});

  @override
  void paint(Canvas canvas, Size size) {
    final dx = sizeGrid == 3 ? 17.0 : 26.0;
    final dy = sizeGrid == 3 ? 9.0 : 13.0;
    final h = sizeGrid == 3 ? 16.0 : 24.0;
    final originX = size.width * 0.50;
    final originY = size.height * (sizeGrid == 3 ? 0.34 : 0.38);

    for (int r = 0; r < sizeGrid; r++) {
      for (int c = 0; c < sizeGrid; c++) {
        final idx = r * sizeGrid + c;
        final colorVal = idx < grid.length ? grid[idx] : 0x00000000;
        if (colorVal == 0x00000000) continue;
        final stack = heights != null && idx < heights!.length ? heights![idx] : 1;
        final top = Color(colorVal);
        final left = Color.lerp(top, Colors.black, 0.22)!;
        final right = Color.lerp(top, Colors.black, 0.38)!;

        for (int z = 0; z < stack; z++) {
          final cx = originX + (c - r) * dx;
          final cy = originY + (c + r) * dy - z * h;
          final topPath = Path()..moveTo(cx, cy - dy)..lineTo(cx + dx, cy)..lineTo(cx, cy + dy)..lineTo(cx - dx, cy)..close();
          final leftPath = Path()..moveTo(cx - dx, cy)..lineTo(cx, cy + dy)..lineTo(cx, cy + dy + h)..lineTo(cx - dx, cy + h)..close();
          final rightPath = Path()..moveTo(cx + dx, cy)..lineTo(cx, cy + dy)..lineTo(cx, cy + dy + h)..lineTo(cx + dx, cy + h)..close();
          canvas.drawPath(leftPath, Paint()..color = left);
          canvas.drawPath(rightPath, Paint()..color = right);
          canvas.drawPath(topPath, Paint()..color = top);
          final s = Paint()..color = const Color(0xFF1E1B4B)..style = PaintingStyle.stroke..strokeWidth = 1.3;
          canvas.drawPath(topPath, s);
          canvas.drawPath(leftPath, s);
          canvas.drawPath(rightPath, s);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class NumberBox extends StatelessWidget {
  final String text;
  final bool isQuestion;
  const NumberBox({super.key, required this.text, required this.isQuestion});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isQuestion ? const Color(0xFF7C3AED) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF7C3AED), width: 2),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w900,
          color: isQuestion ? Colors.white : const Color(0xFF3B0764),
        ),
      ),
    );
  }
}

class SubGrid2x2 extends StatelessWidget {
  final List<int> sub;
  final Color color;
  const SubGrid2x2({super.key, required this.sub, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF7C3AED), width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
        itemCount: 4,
        itemBuilder: (_, i) => Container(
          decoration: BoxDecoration(
            color: sub[i] == 1 ? color : Colors.white,
            border: Border.all(color: const Color(0xFFDDD6FE), width: 0.6),
          ),
        ),
      ),
    );
  }
}

class CubeGridPainter extends CustomPainter {
  final List<int> grid;
  final int sizeGrid;
  CubeGridPainter({required this.grid, this.sizeGrid = 2});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / sizeGrid;
    final h = size.height / sizeGrid;
    for (int i = 0; i < sizeGrid * sizeGrid; i++) {
      final color = i < grid.length ? grid[i] : 0x00000000;
      if (color == 0x00000000) continue;
      final r = Rect.fromLTWH((i % sizeGrid) * w, (i ~/ sizeGrid) * h, w - 2, h - 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(6)),
        Paint()..color = Color(color),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PaperFoldInstructionPainter extends CustomPainter {
  final int foldDir;
  final int holePos;
  final int holeShape;
  PaperFoldInstructionPainter({required this.foldDir, required this.holePos, this.holeShape = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(6, 6, size.width - 12, size.height - 12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.shift(const Offset(0, 3)), const Radius.circular(8)),
      Paint()..color = Colors.black12,
    );
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()..color = const Color(0xFF7C3AED)..style = PaintingStyle.stroke..strokeWidth = 2,
    );

    final dash = Paint()..color = const Color(0xFFEA580C)..strokeWidth = 2;
    if (foldDir == 0 || foldDir == 2) {
      for (double y = 10; y < size.height - 10; y += 10) {
        canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, y + 5), dash);
      }
    }
    if (foldDir == 1 || foldDir == 2) {
      for (double x = 10; x < size.width - 10; x += 10) {
        canvas.drawLine(Offset(x, size.height / 2), Offset(x + 5, size.height / 2), dash);
      }
    }
    const offsets = [Offset(0.28, 0.28), Offset(0.72, 0.28), Offset(0.28, 0.72), Offset(0.72, 0.72)];
    final ho = offsets[holePos % 4];
    drawBasicShape(canvas, holeShape, Offset(size.width * ho.dx, size.height * ho.dy), 6.5, const Color(0xFF1E1B4B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PaperHolesPainter extends CustomPainter {
  final List<int> holes;
  final int holeShape;
  PaperHolesPainter({required this.holes, this.holeShape = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()..color = const Color(0xFF6D28D9)..style = PaintingStyle.stroke..strokeWidth = 2,
    );
    canvas.drawLine(Offset(size.width / 2, 4), Offset(size.width / 2, size.height - 4), Paint()..color = const Color(0xFFD8B4FE)..strokeWidth = 1.2);
    canvas.drawLine(Offset(4, size.height / 2), Offset(size.width - 4, size.height / 2), Paint()..color = const Color(0xFFD8B4FE)..strokeWidth = 1.2);
    const offsets = [Offset(0.28, 0.28), Offset(0.72, 0.28), Offset(0.28, 0.72), Offset(0.72, 0.72)];
    for (final h in holes) {
      final o = offsets[h % 4];
      drawBasicShape(canvas, holeShape, Offset(size.width * o.dx, size.height * o.dy), 7.0, const Color(0xFF1E1B4B));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
