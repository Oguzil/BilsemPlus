import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';

class QuestionVisualCard extends StatelessWidget {
  final BilsemQuestion question;
  final bool hideMemoryContent;

  const QuestionVisualCard({
    super.key,
    required this.question,
    this.hideMemoryContent = false,
  });

  @override
  Widget build(BuildContext context) {
    if (question.isMemoryQuestion && hideMemoryContent) {
      return Container(
        height: 165,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF3E8FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC084FC), width: 2),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.visibility_off_rounded, color: Color(0xFF6D28D9), size: 36),
            SizedBox(height: 8),
            Text(
              'Tablo gizlendi — aklında kalanı seç!',
              style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF4C1D95)),
            ),
          ],
        ),
      );
    }

    switch (question.kind) {
      case QuestionKind.topViewRings:
        final rings = (question.payload['rings'] as List).cast<int>();
        return Center(
          child: SizedBox(
            width: 150,
            height: 150,
            child: CustomPaint(painter: _RingTowerPainter(rings: rings, topOnly: false)),
          ),
        );
      case QuestionKind.topViewCubes:
        final grid = (question.payload['grid'] as List).cast<int>();
        return Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.visibility_rounded, size: 16, color: Color(0xFF6D28D9)),
                SizedBox(width: 4),
                Text('Üstten Bak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF6D28D9))),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 190,
              height: 160,
              child: CustomPaint(painter: _IsoCubeBlockPainter(grid: grid)),
            ),
          ],
        );
      case QuestionKind.balanceLines:
        final lines = (question.payload['lines'] as List).cast<String>();
        return Column(
          children: lines
              .map(
                (line) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFDDD6FE)),
                  ),
                  child: Text(
                    line,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF3B0764)),
                  ),
                ),
              )
              .toList(),
        );
      case QuestionKind.numberBoxes:
        final boxes = (question.payload['boxes'] as List).cast<int>();
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            ...boxes.map((n) => _NumberBox(text: '$n', isQuestion: false)),
            const _NumberBox(text: '?', isQuestion: true),
          ],
        );
      case QuestionKind.memoryGrid:
        final active = (question.payload['active'] as List).cast<int>().toSet();
        return Center(
          child: SizedBox(
            width: 148,
            height: 148,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: 16,
              itemBuilder: (_, i) => Container(
                decoration: BoxDecoration(
                  color: active.contains(i) ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        );
      case QuestionKind.paperFold:
        final foldDir = question.payload['foldDir'] as int? ?? 0;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: CustomPaint(painter: _PaperFoldInstructionPainter(foldDir: foldDir)),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED), size: 24),
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF7C3AED), width: 2),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
              ),
              child: const Text('?', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
            ),
          ],
        );
      case QuestionKind.patternCompletion:
        final fullBg = (question.payload['fullBg'] as List).cast<int>();
        final fullIc = (question.payload['fullIc'] as List).cast<int>();
        return Center(
          child: SizedBox(
            width: 176,
            height: 176,
            child: Stack(
              children: [
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
                  itemCount: 16,
                  itemBuilder: (_, i) {
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Color(fullBg[i]),
                        border: Border.all(color: Colors.white, width: 0.6),
                      ),
                      child: Icon(Icons.diamond_rounded, color: Color(fullIc[i]), size: 18),
                    );
                  },
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: 88,
                  height: 88,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3FF),
                      border: Border.all(color: const Color(0xFF7C3AED), width: 3),
                    ),
                    child: const Text('?', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                  ),
                ),
              ],
            ),
          ),
        );
      case QuestionKind.cubeFace:
        final top = Color(question.payload['top'] as int? ?? 0xFF38BDF8);
        final cycle = (question.payload['cycle'] as List).cast<int>();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _SingleIsoCube(top: top, left: Color(cycle[0]), right: Color(cycle[1]), askLeft: false),
            _SingleIsoCube(top: top, left: Color(cycle[1]), right: Color(cycle[2]), askLeft: false),
            _SingleIsoCube(top: top, left: Color(cycle[2]), right: Color(cycle[3]), askLeft: false),
            _SingleIsoCube(top: top, left: Colors.white, right: Color(cycle[0]), askLeft: true),
          ],
        );
      case QuestionKind.cipherMatch:
        final pairs = (question.payload['pairs'] as List)
            .map((e) => (e as List).cast<String>())
            .toList();
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: pairs
                  .map(
                    (p) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFC4B5FD)),
                      ),
                      child: Column(
                        children: [
                          Text(p[0], style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
                          const Icon(Icons.arrow_downward_rounded, size: 14, color: Color(0xFF7C3AED)),
                          Text(p[1], style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('İstenen: UKM', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
            ),
          ],
        );
      case QuestionKind.matrix3x3:
        final cells = (question.payload['cells'] as List)
            .map((e) => (e as List).cast<int>())
            .toList();
        final color = Color(question.payload['color'] as int? ?? 0xFF14B8A6);
        return Center(
          child: SizedBox(
            width: 168,
            height: 168,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: 9,
              itemBuilder: (_, i) {
                if (i == 8) {
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF7C3AED), width: 2),
                    ),
                    child: const Text('?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                  );
                }
                return _SubGrid2x2(sub: cells[i], color: color);
              },
            ),
          ),
        );
    }
  }
}

class OptionVisualContent extends StatelessWidget {
  final BilsemQuestion question;
  final int index;

  const OptionVisualContent({super.key, required this.question, required this.index});

  @override
  Widget build(BuildContext context) {
    final p = question.optionPayloads[index];
    switch (question.kind) {
      case QuestionKind.topViewRings:
        final rings = (p['rings'] as List).cast<int>();
        return SizedBox(width: 82, height: 82, child: CustomPaint(painter: _RingTowerPainter(rings: rings, topOnly: true)));
      case QuestionKind.topViewCubes:
        final grid = (p['grid'] as List).cast<int>();
        return SizedBox(width: 76, height: 76, child: CustomPaint(painter: _CubeGridPainter(grid: grid)));
      case QuestionKind.memoryGrid:
        final active = (p['active'] as List).cast<int>().toSet();
        return SizedBox(
          width: 76,
          height: 76,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: 16,
            itemBuilder: (_, i) => Container(
              decoration: BoxDecoration(
                color: active.contains(i) ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      case QuestionKind.paperFold:
        final holes = (p['holes'] as List).cast<int>();
        return SizedBox(width: 78, height: 78, child: CustomPaint(painter: _PaperHolesPainter(holes: holes)));
      case QuestionKind.patternCompletion:
        final cells = (p['cells'] as List).map((e) => (e as List).cast<int>()).toList();
        return SizedBox(
          width: 78,
          height: 78,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
            itemCount: 4,
            itemBuilder: (_, i) => Container(
              alignment: Alignment.center,
              color: Color(cells[i][0]),
              child: Icon(Icons.diamond_rounded, color: Color(cells[i][1]), size: 22),
            ),
          ),
        );
      case QuestionKind.cubeFace:
        return Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Color(p['color'] as int),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF4C1D95), width: 1.5),
          ),
        );
      case QuestionKind.matrix3x3:
        final sub = (p['sub'] as List).cast<int>();
        return SizedBox(width: 72, height: 72, child: _SubGrid2x2(sub: sub, color: Color(p['color'] as int)));
      case QuestionKind.balanceLines:
      case QuestionKind.numberBoxes:
      case QuestionKind.cipherMatch:
        return Text(
          p['text'] as String? ?? '',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF3B0764)),
        );
    }
  }
}

class _SingleIsoCube extends StatelessWidget {
  final Color top;
  final Color left;
  final Color right;
  final bool askLeft;
  const _SingleIsoCube({required this.top, required this.left, required this.right, required this.askLeft});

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

class _IsoCubeBlockPainter extends CustomPainter {
  final List<int> grid;
  _IsoCubeBlockPainter({required this.grid});

  @override
  void paint(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.50, size.height * 0.34), // arka-sol
      Offset(size.width * 0.68, size.height * 0.45), // arka-sağ
      Offset(size.width * 0.32, size.height * 0.45), // ön-sol
      Offset(size.width * 0.50, size.height * 0.56), // ön-sağ
    ];
    for (int i = 0; i < 4; i++) {
      final c = grid[i];
      if (c == 0x00000000) continue;
      final top = Color(c);
      final left = Color.lerp(top, Colors.black, 0.22)!;
      final right = Color.lerp(top, Colors.black, 0.38)!;
      final p = positions[i];
      final dx = 28.0, dy = 14.0, h = 28.0;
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

class _NumberBox extends StatelessWidget {
  final String text;
  final bool isQuestion;
  const _NumberBox({required this.text, required this.isQuestion});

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

class _SubGrid2x2 extends StatelessWidget {
  final List<int> sub;
  final Color color;
  const _SubGrid2x2({required this.sub, required this.color});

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

class _RingTowerPainter extends CustomPainter {
  final List<int> ring
