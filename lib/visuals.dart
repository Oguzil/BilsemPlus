import 'dart:math';
import 'package:flutter/material.dart';
import 'generator.dart';
import 'models.dart';

class VisualRenderer extends StatelessWidget {
  final VisualSpec spec;
  final double size;

  const VisualRenderer({super.key, required this.spec, required this.size});

  @override
  Widget build(BuildContext context) {
    if (spec.type == VisualType.textBadge) {
      return Container(
        width: size,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC7D2FE), width: 2),
        ),
        child: Text(
          spec.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: size > 150 ? 20 : 17,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E293B),
          ),
        ),
      );
    }

    if (spec.type == VisualType.analogyPair) {
      final shapeA = spec.data.isNotEmpty ? spec.data[0] : 0;
      final rotA = spec.data.length > 1 ? spec.data[1] : 0;
      final rotStep = spec.data.length > 2 ? spec.data[2] : 1;
      final shapeB = spec.data.length > 3 ? spec.data[3] : 1;
      final rotB = spec.data.length > 4 ? spec.data[4] : 0;

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VisualRenderer(spec: VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeA, rotationQuarter: rotA, primaryColor: const Color(0xFF2563EB)), size: 68),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_forward_rounded, color: Color(0xFF4F46E5), size: 20),
                Text('${rotStep * 90}°', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          VisualRenderer(spec: VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeA, rotationQuarter: (rotA + rotStep) % 4, primaryColor: const Color(0xFFEA580C)), size: 68),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('|', style: TextStyle(fontSize: 22, color: Color(0xFF94A3B8)))),
          VisualRenderer(spec: VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeB, rotationQuarter: rotB, primaryColor: const Color(0xFF2563EB)), size: 68),
        ],
      );
    }

    return SizedBox(width: size, height: size, child: CustomPaint(painter: _BilsemPainter(spec)));
  }
}

class _BilsemPainter extends CustomPainter {
  final VisualSpec spec;
  _BilsemPainter(this.spec);

  @override
  void paint(Canvas canvas, Size size) {
    switch (spec.type) {
      case VisualType.asymmetricShape:
        _drawAsymmetric(canvas, size, spec.shapeId, spec.rotationQuarter, spec.flipX, spec.silhouette, spec.primaryColor, spec.accentColor);
        break;
      case VisualType.matrixGrid:
        _drawMatrix(canvas, size);
        break;
      case VisualType.patternRow:
        _drawPattern(canvas, size);
        break;
      case VisualType.cubeStack:
        _drawCubes(canvas, size);
        break;
      case VisualType.pieSlices:
        _drawPie(canvas, size);
        break;
      case VisualType.memoryGrid:
        _drawMemoryGrid(canvas, size);
        break;
      case VisualType.topViewGrid:
        _drawTopViewGrid(canvas, size);
        break;
      case VisualType.paperFold:
        _drawPaperFold(canvas, size);
        break;
      case VisualType.patternGrid:
        _drawPatternGrid(canvas, size);
        break;
      case VisualType.textBadge:
      case VisualType.analogyPair:
        break;
    }
  }

  void _drawAsymmetric(Canvas canvas, Size size, int shapeId, int rotQ, bool flipX, bool silhouette, Color mainColor, Color accent) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    if (flipX) canvas.scale(-1, 1);
    canvas.rotate(rotQ * pi / 2);

    final r = size.width * 0.38;
    final fillPaint = Paint()..color = silhouette ? const Color(0xFF0F172A) : mainColor..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = const Color(0xFF0F172A)..style = PaintingStyle.stroke..strokeWidth = size.width * 0.035..strokeJoin = StrokeJoin.round;

    final path = Path();
    if (shapeId == 0) {
      path.moveTo(-r, -r); path.lineTo(-r * 0.2, -r); path.lineTo(-r * 0.2, r * 0.2); path.lineTo(r, r * 0.2); path.lineTo(r, r); path.lineTo(-r, r); path.close();
    } else if (shapeId == 1) {
      path.moveTo(0, -r); path.lineTo(r * 0.85, 0); path.lineTo(r * 0.25, 0); path.lineTo(r * 0.25, r); path.lineTo(-r * 0.65, r); path.lineTo(-r * 0.65, r * 0.35); path.lineTo(-r * 0.25, r * 0.35); path.lineTo(-r * 0.25, 0); path.lineTo(-r * 0.85, 0); path.close();
    } else if (shapeId == 2) {
      path.moveTo(-r * 0.8, -r); path.lineTo(r * 0.8, -r); path.lineTo(r * 0.8, 0); path.lineTo(-r * 0.1, 0); path.lineTo(-r * 0.1, r); path.lineTo(-r * 0.8, r); path.close();
    } else {
      path.moveTo(-r * 0.7, -r); path.lineTo(r, r * 0.4); path.lineTo(r * 0.2, r); path.lineTo(-r * 0.7, r); path.close();
    }

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Düzeltme: Gölge (silüet) içinde de yuvarlak delik beyaz olarak net görünür!
    final dotPos = Offset(-r * 0.55, -r * 0.55);
    canvas.drawCircle(dotPos, size.width * 0.085, Paint()..color = silhouette ? Colors.white : accent);
    if (!silhouette) {
      canvas.drawCircle(dotPos, size.width * 0.085, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = size.width * 0.025);
    }
    canvas.restore();
  }

  void _drawMatrix(Canvas canvas, Size size) {
    final cell = size.width / 3;
    final gridPaint = Paint()..color = const Color(0xFF94A3B8)..style = PaintingStyle.stroke..strokeWidth = 2;
    for (int i = 0; i < 9; i++) {
      final rect = Rect.fromLTWH((i % 3) * cell, (i ~/ 3) * cell, cell, cell);
      canvas.drawRect(rect, gridPaint);
      final val = spec.data[i];
      if (val == -1) {
        final tp = TextPainter(text: const TextSpan(text: '?', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF4F46E5))), textDirection: TextDirection.ltr)..layout();
        tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
      } else {
        canvas.save(); canvas.translate(rect.left, rect.top);
        _drawAsymmetric(canvas, Size(cell, cell), val, 0, false, false, QuestionGenerator.palette[val % 5], const Color(0xFFEF4444));
        canvas.restore();
      }
    }
  }

  void _drawPattern(Canvas canvas, Size size) {
    final count = spec.data.length + 1;
    final cell = size.width / count;
    final top = (size.height - cell) / 2;
    for (int i = 0; i < count; i++) {
      final rect = Rect.fromLTWH(i * cell, top, cell, cell);
      if (i == count - 1) {
        final tp = TextPainter(text: const TextSpan(text: '?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF4F46E5))), textDirection: TextDirection.ltr)..layout();
        tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
      } else {
        final val = spec.data[i];
        canvas.save(); canvas.translate(rect.left, rect.top);
        _drawAsymmetric(canvas, Size(cell, cell), val, 0, false, false, QuestionGenerator.palette[val % 5], const Color(0xFFEF4444));
        canvas.restore();
      }
    }
  }

  void _drawCubes(Canvas canvas, Size size) {
    final h = spec.data;
    final unit = size.width * 0.16;
    final origin = Offset(size.width / 2, size.height * 0.78);
    void drawSingleCube(double gx, double gy, double gz) {
      final cx = origin.dx + (gx - gy) * unit * 0.86;
      final cy = origin.dy + (gx + gy) * unit * 0.5 - gz * unit;
      final top = Path()..moveTo(cx, cy - unit)..lineTo(cx + unit * 0.86, cy - unit * 0.5)..lineTo(cx, cy)..lineTo(cx - unit * 0.86, cy - unit * 0.5)..close();
      final left = Path()..moveTo(cx - unit * 0.86, cy - unit * 0.5)..lineTo(cx, cy)..lineTo(cx, cy + unit)..lineTo(cx - unit * 0.86, cy + unit * 0.5)..close();
      final right = Path()..moveTo(cx + unit * 0.86, cy - unit * 0.5)..lineTo(cx, cy)..lineTo(cx, cy + unit)..lineTo(cx + unit * 0.86, cy + unit * 0.5)..close();
      final stroke = Paint()..color = const Color(0xFF0F172A)..style = PaintingStyle.stroke..strokeWidth = 2;
      canvas.drawPath(top, Paint()..color = const Color(0xFF60A5FA));
      canvas.drawPath(left, Paint()..color = const Color(0xFF2563EB));
      canvas.drawPath(right, Paint()..color = const Color(0xFF1D4ED8));
      canvas.drawPath(top, stroke); canvas.drawPath(left, stroke); canvas.drawPath(right, stroke);
    }
    final coords = [(0.0, 0.0, h[0]), (0.0, 1.0, h[1]), (1.0, 0.0, h[2]), (1.0, 1.0, h[3])];
    for (final c in coords) { for (int z = 0; z < c.$3; z++) { drawSingleCube(c.$1, c.$2, z.toDouble()); } }
  }

  void _drawTopViewGrid(Canvas canvas, Size size) {
    final cell = size.width / 2;
    final stroke = Paint()..color = const Color(0xFF0F172A)..style = PaintingStyle.stroke..strokeWidth = 2.5;
    for (int i = 0; i < 4; i++) {
      final rect = Rect.fromLTWH((i % 2) * cell + 4, (i ~/ 2) * cell + 4, cell - 8, cell - 8);
      final val = spec.data[i];
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)), Paint()..color = val > 0 ? const Color(0xFFDBEAFE) : const Color(0xFFF1F5F9));
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)), stroke);
      final tp = TextPainter(text: TextSpan(text: '$val', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A))), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
    }
  }

  void _drawPaperFold(Canvas canvas, Size size) {
    // data: [isQuestion(1/0), holeIndex(0..3), ...]
    final rect = Rect.fromLTWH(size.width * 0.12, size.height * 0.12, size.width * 0.76, size.height * 0.76);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)), Paint()..color = const Color(0xFFE0F2FE));
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)), Paint()..color = const Color(0xFF0284C7)..style = PaintingStyle.stroke..strokeWidth = 3);

    final dash = Paint()..color = const Color(0xFF64748B)..strokeWidth = 1.5;
    canvas.drawLine(Offset(size.width / 2, rect.top), Offset(size.width / 2, rect.bottom), dash);
    canvas.drawLine(Offset(rect.left, size.height / 2), Offset(rect.right, size.height / 2), dash);

    final q = size.width * 0.25;
    final centers = [
      Offset(rect.left + q * 0.75, rect.top + q * 0.75),
      Offset(rect.right - q * 0.75, rect.top + q * 0.75),
      Offset(rect.left + q * 0.75, rect.bottom - q * 0.75),
      Offset(rect.right - q * 0.75, rect.bottom - q * 0.75),
    ];
    for (final idx in spec.data) {
      if (idx >= 0 && idx < 4) {
        canvas.drawCircle(centers[idx], size.width * 0.08, Paint()..color = const Color(0xFF0F172A));
      }
    }
  }

  void _drawPie(Canvas canvas, Size size) {
    // data: [slicesCount, missingIndex, isQuestion(1/0)]
    final slices = spec.data.length >= 3 ? spec.data[0] : 4;
    final targetSlice = spec.data.length >= 3 ? spec.data[1] : spec.data[0];
    final isWholeWithHole = spec.data.length >= 3 ? (spec.data[2] == 1) : (spec.data[1] == 1);
    final rect = Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: size.width * 0.4);
    final fill = Paint()..color = spec.primaryColor;
    final stroke = Paint()..color = const Color(0xFF0F172A)..style = PaintingStyle.stroke..strokeWidth = 2.5;
    final step = (2 * pi) / slices;

    for (int i = 0; i < slices; i++) {
      if (isWholeWithHole ? (i != targetSlice) : (i == targetSlice)) {
        canvas.drawArc(rect, i * step, step, true, fill);
        canvas.drawArc(rect, i * step, step, true, stroke);
      }
    }
  }

  void _drawMemoryGrid(Canvas canvas, Size size) {
    // data: [gridSize, activeIndexes...]
    final gridSize = (spec.data.isNotEmpty && spec.data[0] == 4) ? 4 : 3;
    final actives = (spec.data.isNotEmpty && (spec.data[0] == 3 || spec.data[0] == 4)) ? spec.data.sublist(1) : spec.data;
    final cell = size.width / gridSize;
    for (int i = 0; i < gridSize * gridSize; i++) {
      final rect = Rect.fromLTWH((i % gridSize) * cell + 3, (i ~/ gridSize) * cell + 3, cell - 6, cell - 6);
      final isActive = actives.contains(i);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(7)), Paint()..color = isActive ? spec.primaryColor : const Color(0xFFE2E8F0));
    }
  }

  void _drawPatternGrid(Canvas canvas, Size size) {
    final cell = size.width / 3;
    final stroke = Paint()..color = const Color(0xFF94A3B8)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    for (int i = 0; i < 9; i++) {
      final rect = Rect.fromLTWH((i % 3) * cell, (i ~/ 3) * cell, cell, cell);
      final val = spec.data[i];
      if (val == -1) {
        canvas.drawRect(rect, Paint()..color = const Color(0xFFFEF3C7));
        final tp = TextPainter(text: const TextSpan(text: '?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFFD97706))), textDirection: TextDirection.ltr)..layout();
        tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
      } else {
        canvas.drawRect(rect, Paint()..color = QuestionGenerator.palette[val % 5].withOpacity(0.85));
      }
      canvas.drawRect(rect, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _BilsemPainter oldDelegate) => true;
}

class ScratchpadPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  ScratchpadPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFEF4444)..strokeWidth = 4.0..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      for (int i = 0; i < stroke.length - 1; i++) { canvas.drawLine(stroke[i], stroke[i + 1], paint); }
    }
  }

  @override
  bool shouldRepaint(covariant ScratchpadPainter oldDelegate) => true;
}
