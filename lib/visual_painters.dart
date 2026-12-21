import 'dart:math';
import 'package:flutter/material.dart';

// 1. Yan Profil Halka Kule (Soru) & Üstten Halka Görünümü (Şıklar)
class RingTowerSidePainter extends CustomPainter {
  final List<int> rings;
  RingTowerSidePainter({required this.rings});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    // Ahşap taban ve çubuk
    final pegPaint = Paint()..color = const Color(0xFFB45309);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx - 7, 14, 14, size.height - 26), const Radius.circular(6)),
      pegPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(16, size.height - 18, size.width - 32, 12), const Radius.circular(6)),
      Paint()..color = const Color(0xFF92400E),
    );

    final count = rings.length;
    final ringH = (size.height - 46) / count;
    for (int i = 0; i < count; i++) {
      // i = 0 en alt (en geniş)
      final w = (size.width - 28) * (1 - i * 0.19);
      final bottomY = size.height - 20 - i * ringH;
      final rect = Rect.fromLTWH(cx - w / 2, bottomY - ringH + 3, w, ringH - 4);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(ringH / 2));
      canvas.drawRRect(rrect, Paint()..color = Color(rings[i]));
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = const Color(0xFF1E1B4B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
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
      final r = maxR * (1 - i * 0.21);
      canvas.drawCircle(c, r, Paint()..color = Color(rings[i]));
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.drawCircle(c, maxR * 0.13, Paint()..color = const Color(0xFF78350F));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 2. Gölge Eşleştirme (Renkli-Beyaz Katmanlı Tüpler)
class ShadowTubesPainter extends CustomPainter {
  final List<int>? colors;
  final List<int> mask;
  final bool isShadow;

  ShadowTubesPainter({this.colors, required this.mask, required this.isShadow});

  Color _fill(int idx) {
    if (isShadow) {
      return mask[idx] == 1 ? const Color(0xFF0F172A) : Colors.white;
    }
    return Color(colors![idx]);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isShadow ? 1.2 : 1.8;

    // 4 dikey tüp
    final xs = [0.16, 0.38, 0.62, 0.84];
    final tubeW = size.width * 0.14;
    final tubeH = size.height * 0.72;
    final topY = size.height * 0.14;

    for (int i = 0; i < 4; i++) {
      final r = Rect.fromLTWH(size.width * xs[i] - tubeW / 2, topY, tubeW, tubeH);
      final rr = RRect.fromRectAndCorners(
        r,
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
        bottomLeft: Radius.circular(tubeW / 2),
        bottomRight: Radius.circular(tubeW / 2),
      );
      canvas.drawRRect(rr, Paint()..color = _fill(i));
      canvas.drawRRect(rr, stroke);
    }

    // 2 yatay tüp (sol ve sağ)
    final hTubeH = size.height * 0.24;
    final hTubeY = size.height * 0.36;
    final leftH = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.13, hTubeY, size.width * 0.36, hTubeH),
      Radius.circular(hTubeH / 2),
    );
    final rightH = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.51, hTubeY, size.width * 0.36, hTubeH),
      Radius.circular(hTubeH / 2),
    );
    canvas.drawRRect(leftH, Paint()..color = _fill(4));
    canvas.drawRRect(leftH, stroke);
    canvas.drawRRect(rightH, Paint()..color = _fill(5));
    canvas.drawRRect(rightH, stroke);

    // 2 daire kapak
    final capR = hTubeH * 0.38;
    final c1 = Offset(size.width * 0.21, hTubeY + hTubeH / 2);
    final c2 = Offset(size.width * 0.79, hTubeY + hTubeH / 2);
    canvas.drawCircle(c1, capR, Paint()..color = _fill(6));
    canvas.drawCircle(c1, capR, stroke);
    canvas.drawCircle(c2, capR, Paint()..color = _fill(7));
    canvas.drawCircle(c2, capR, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 3. İç-Dış Şekil & Matris Üst Üste Bindirme Yardımcıları
void drawBasicShape(Canvas canvas, int shape, Offset center, double radius, Color fill, {Color? strokeColor, double strokeWidth = 1.6}) {
  final paint = Paint()..color = fill;
  final stroke = strokeColor == null
      ? null
      : (Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth);

  if (shape == 0) {
    // Kare
    final rr = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: radius * 1.8, height: radius * 1.8),
      Radius.circular(radius * 0.22),
    );
    canvas.drawRRect(rr, paint);
    if (stroke != null) canvas.drawRRect(rr, stroke);
  } else if (shape == 1) {
    // Daire
    canvas.drawCircle(center, radius * 0.92, paint);
    if (stroke != null) canvas.drawCircle(center, radius * 0.92, stroke);
  } else if (shape == 2) {
    // Yıldız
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
    // Üçgen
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
  ArrowDirectionPainter({required this.deg});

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
    canvas.drawPath(path, Paint()..color = const Color(0xFF14B8A6));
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
    drawBasicShape(canvas, shape, c, min(size.width, size.height) * 0.24, color, strokeColor: const Color(0xFF1E293B), strokeWidth: 1.4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 4. Döndürme & Renk Kuralı (L-şekli / Köşeli Üçgen + Kırmızı Nokta)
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
      // L-şekli
      path = Path()
        ..moveTo(-s, -s)
        ..lineTo(-s * 0.2, -s)
        ..lineTo(-s * 0.2, s * 0.2)
        ..lineTo(s, s * 0.2)
        ..lineTo(s, s)
        ..lineTo(-s, s)
        ..close();
      dotPos = Offset(-s * 0.6, -s * 0.6);
    } else {
      // Köşeli üçgen ok
      path = Path()
        ..moveTo(-s, -s)
        ..lineTo(s, 0)
        ..lineTo(s * 0.2, s)
        ..lineTo(-s, s)
        ..close();
      dotPos = Offset(-s * 0.65, -s * 0.55);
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

// 5. 6x6 Üçgenli veya 4x4 Kareli Hafıza Izgarası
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

// 6. Mevcut 3D Küp, Sayı Kutusu, Matris ve Kağıt Katlama Painter'ları
class SingleIsoCube extends StatelessWidget {
  final Color top;
  final Color left;
  final Color right;
  final bool askLeft;
  const SingleIsoCube({super.key, required this.top, required this.left, required this.right, required this.askLeft});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 68,
      child: CustomPaint(painter: _SingleIsoCubePainter(top: top, left: left, right: right, askLeft: askLeft)),
    );
  }
}

class _SingleIsoCubePainter extends CustomPainter {
  final Color top;
  final Color left;
  final Color right;
  final bool askLeft;
  _SingleIsoCubePainter({required this.top, required this.left, required this.right, required this.askLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const dx = 22.0, dy = 12.0, h = 24.0;
    final topP = Path()
      ..moveTo(cx, cy - dy * 2)
      ..lineTo(cx + dx, cy - dy)
      ..lineTo(cx, cy)
      ..lineTo(cx - dx, cy - dy)
      ..close();
    final leftP = Path()
      ..moveTo(cx - dx, cy - dy)
      ..lineTo(cx, cy)
      ..lineTo(cx, cy + h)
      ..lineTo(cx - dx, cy - dy + h)
      ..close();
    final rightP = Path()
      ..moveTo(cx + dx, cy - dy)
      ..lineTo(cx, cy)
      ..lineTo(cx, cy + h)
      ..lineTo(cx + dx, cy - dy + h)
      ..close();
    canvas.drawPath(topP, Paint()..color = top);
    canvas.drawPath(leftP, Paint()..color = left);
    canvas.drawPath(rightP, Paint()..color = right);
    final stroke = Paint()..color = const Color(0xFF1E1B4B)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawPath(topP, stroke);
    canvas.drawPath(leftP, stroke);
    canvas.drawPath(rightP, stroke);

    if (askLeft) {
      final tp = TextPainter(
        text: const TextSpan(text: '?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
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
  IsoCubeBlockPainter({required this.grid});

  @override
  void paint(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.50, size.height * 0.34),
      Offset(size.width * 0.68, size.height * 0.45),
      Offset(size.width * 0.32, size.height * 0.45),
      Offset(size.width * 0.50, size.height * 0.56),
    ];
    for (int i = 0; i < 4; i++) {
      final c = grid[i];
      if (c == 0x00000000) continue;
      final top = Color(c);
      final left = Color.lerp(top, Colors.black, 0.22)!;
      final right = Color.lerp(top, Colors.black, 0.38)!;
      final p = positions[i];
      const dx = 28.0, dy = 14.0, h = 28.0;
      final topPath = Path()
        ..moveTo(p.dx, p.dy - dy)
        ..lineTo(p.dx + dx, p.dy)
        ..lineTo(p.dx, p.dy + dy)
        ..lineTo(p.dx - dx, p.dy)
        ..close();
      final leftPath = Path()
        ..moveTo(p.dx - dx, p.dy)
        ..lineTo(p.dx, p.dy + dy)
        ..lineTo(p.dx, p.dy + dy + h)
        ..lineTo(p.dx - dx, p.dy + h)
        ..close();
      final rightPath = Path()
        ..moveTo(p.dx + dx, p.dy)
        ..lineTo(p.dx, p.dy + dy)
        ..lineTo(p.dx, p.dy + dy + h)
        ..lineTo(p.dx + dx, p.dy + h)
        ..close();
      canvas.drawPath(leftPath, Paint()..color = left);
      canvas.drawPath(rightPath, Paint()..color = right);
      canvas.drawPath(topPath, Paint()..color = top);
      final s = Paint()..color = const Color(0xFF1E1B4B)..style = PaintingStyle.stroke..strokeWidth = 1.4;
      canvas.drawPath(topPath, s);
      canvas.drawPath(leftPath, s);
      canvas.drawPath(rightPath, s);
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
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: isQuestion ? Colors.white : const Color(0xFF3B0764)),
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
  CubeGridPainter({required this.grid});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 2;
    final h = size.height / 2;
    for (int i = 0; i < 4; i++) {
      final color = grid[i];
      if (color == 0x00000000) continue;
      final r = Rect.fromLTWH((i % 2) * w, (i ~/ 2) * h, w - 2, h - 2);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), Paint()..color = Color(color));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PaperFoldInstructionPainter extends CustomPainter {
  final int foldDir;
  final int holePos;
  PaperFoldInstructionPainter({required this.foldDir, required this.holePos});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(6, 6, size.width - 12, size.height - 12);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.shift(const Offset(0, 3)), const Radius.circular(8)), Paint()..color = Colors.black12);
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
      canvas.drawLine(Offset(size.width * 0.24, size.height * 0.5), Offset(size.width * 0.74, size.height * 0.5), dash);
    }
    if (foldDir == 1 || foldDir == 2) {
      for (double x = 10; x < size.width - 10; x += 10) {
        canvas.drawLine(Offset(x, size.height / 2), Offset(x + 5, size.height / 2), dash);
      }
      canvas.drawLine(Offset(size.width * 0.5, size.height * 0.24), Offset(size.width * 0.5, size.height * 0.74), dash);
    }
    const offsets = [Offset(0.28, 0.28), Offset(0.72, 0.28), Offset(0.28, 0.72), Offset(0.72, 0.72)];
    final ho = offsets[holePos % 4];
    canvas.drawCircle(Offset(size.width * ho.dx, size.height * ho.dy), 5.5, Paint()..color = const Color(0xFF1E1B4B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PaperHolesPainter extends CustomPainter {
  final List<int> holes;
  PaperHolesPainter({required this.holes});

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
      canvas.drawCircle(Offset(size.width * o.dx, size.height * o.dy), 6.5, Paint()..color = const Color(0xFF1E1B4B));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
