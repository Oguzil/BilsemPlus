import 'dart:math';
import 'package:flutter/material.dart';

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
    const dx = 22.0;
    const dy = 12.0;
    const h = 24.0;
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
      width: 54,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isQuestion ? const Color(0xFF7C3AED) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF7C3AED), width: 2),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: isQuestion ? Colors.white : const Color(0xFF3B0764)),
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

class RingTowerPainter extends CustomPainter {
  final List<int> rings;
  final bool topOnly;
  RingTowerPainter({required this.rings, required this.topOnly});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = min(size.width, size.height) * 0.46;
    for (int i = 0; i < rings.length; i++) {
      final r = maxR * (1 - i * 0.22);
      canvas.drawCircle(c, r, Paint()..color = Color(rings[i]));
      canvas.drawCircle(c, r, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5);
    }
    if (!topOnly) canvas.drawCircle(c, maxR * 0.12, Paint()..color = const Color(0xFF78350F));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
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
  PaperFoldInstructionPainter({required this.foldDir});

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
      canvas.drawLine(Offset(size.width * 0.25, size.height * 0.5), Offset(size.width * 0.72, size.height * 0.5), dash);
      canvas.drawCircle(Offset(size.width * 0.28, size.height * 0.28), 5, Paint()..color = const Color(0xFF1E1B4B));
    }
    if (foldDir == 1 || foldDir == 2) {
      for (double x = 10; x < size.width - 10; x += 10) {
        canvas.drawLine(Offset(x, size.height / 2), Offset(x + 5, size.height / 2), dash);
      }
      canvas.drawLine(Offset(size.width * 0.5, size.height * 0.25), Offset(size.width * 0.5, size.height * 0.72), dash);
      canvas.drawCircle(Offset(size.width * 0.28, size.height * 0.28), 5, Paint()..color = const Color(0xFF1E1B4B));
    }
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
