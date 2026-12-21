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
        height: 170,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF3E8FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC084FC), width: 2),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.visibility_off_rounded, color: Color(0xFF6D28D9), size: 34),
            SizedBox(height: 8),
            Text(
              'Şekil gizlendi — şimdi şıklardan bul!',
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
        return Center(
          child: SizedBox(
            width: 140,
            height: 140,
            child: CustomPaint(painter: _CubeGridPainter(grid: grid)),
          ),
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
        final hole = question.payload['hole'] as int? ?? 0;
        final folds = question.payload['folds'] as int? ?? 2;
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StepChip(label: '1. Katla'),
                const Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED), size: 18),
                _StepChip(label: folds == 2 ? '2. Dörde Katla' : '2. Del'),
                const Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED), size: 18),
                _StepChip(label: '? Açılım'),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 132,
              height: 132,
              child: CustomPaint(painter: _PaperFoldPainter(holes: [hole])),
            ),
          ],
        );
      case QuestionKind.patternCompletion:
        final cells = (question.payload['cells'] as List)
            .map((e) => (e as List).cast<int>())
            .toList();
        return Center(
          child: SizedBox(
            width: 132,
            height: 132,
            child: _Pattern2x2(cells: cells),
          ),
        );
      case QuestionKind.cubeFace:
        final cycle = (question.payload['cycle'] as List).cast<int>();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(4, (i) {
            final isQ = i == 3;
            return Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isQ ? const Color(0xFFF3E8FF) : Color(cycle[i]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF6D28D9), width: 2),
              ),
              child: Text(
                isQ ? '?' : '',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95)),
              ),
            );
          }),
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
      case QuestionKind.visualAnalogy:
        final isKite = question.payload['isKite'] as bool? ?? true;
        final color = Color(question.payload['color'] as int? ?? 0xFFF87171);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _AnalogyItem(isKite: isKite, color: color, scale: 1.0),
            const Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED)),
            _AnalogyItem(isKite: isKite, color: color, scale: 0.55),
            const Text('?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF6D28D9))),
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
        return SizedBox(width: 76, height: 76, child: CustomPaint(painter: _PaperFoldPainter(holes: holes)));
      case QuestionKind.patternCompletion:
        final cells = (p['cells'] as List).map((e) => (e as List).cast<int>()).toList();
        return SizedBox(width: 76, height: 76, child: _Pattern2x2(cells: cells));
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
      case QuestionKind.visualAnalogy:
        return _AnalogyItem(
          isKite: p['shape'] == 'kite',
          color: Color(p['color'] as int),
          scale: (p['scale'] as num).toDouble(),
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
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: isQuestion ? Colors.white : const Color(0xFF3B0764),
        ),
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  final String label;
  const _StepChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF5B21B6))),
    );
  }
}

class _Pattern2x2 extends StatelessWidget {
  final List<List<int>> cells;
  const _Pattern2x2({required this.cells});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
      itemCount: 4,
      itemBuilder: (_, i) => Container(
        alignment: Alignment.center,
        color: Color(cells[i][0]),
        child: Icon(Icons.diamond_rounded, color: Color(cells[i][1]), size: 22),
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

class _AnalogyItem extends StatelessWidget {
  final bool isKite;
  final Color color;
  final double scale;
  const _AnalogyItem({required this.isKite, required this.color, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Icon(
        isKite ? Icons.change_history_rounded : Icons.circle_rounded,
        color: color,
        size: 42,
      ),
    );
  }
}

class _RingTowerPainter extends CustomPainter {
  final List<int> rings;
  final bool topOnly;
  _RingTowerPainter({required this.rings, required this.topOnly});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = min(size.width, size.height) * 0.46;
    for (int i = 0; i < rings.length; i++) {
      final r = maxR * (1 - i * 0.22);
      canvas.drawCircle(c, r, Paint()..color = Color(rings[i]));
      canvas.drawCircle(c, r, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5);
    }
    if (!topOnly) {
      canvas.drawCircle(c, maxR * 0.12, Paint()..color = const Color(0xFF78350F));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CubeGridPainter extends CustomPainter {
  final List<int> grid;
  _CubeGridPainter({required this.grid});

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

class _PaperFoldPainter extends CustomPainter {
  final List<int> holes;
  _PaperFoldPainter({required this.holes});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)), Paint()..color = const Color(0xFFEDE9FE));
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()..color = const Color(0xFF6D28D9)..style = PaintingStyle.stroke..strokeWidth = 2,
    );
    final midX = size.width / 2;
    final midY = size.height / 2;
    canvas.drawLine(Offset(midX, 4), Offset(midX, size.height - 4), Paint()..color = const Color(0xFF9333EA)..strokeWidth = 1.5);
    canvas.drawLine(Offset(4, midY), Offset(size.width - 4, midY), Paint()..color = const Color(0xFF9333EA)..strokeWidth = 1.5);

    const offsets = [
      Offset(0.28, 0.28),
      Offset(0.72, 0.28),
      Offset(0.28, 0.72),
      Offset(0.72, 0.72),
    ];
    for (final h in holes) {
      final o = offsets[h % 4];
      canvas.drawCircle(Offset(size.width * o.dx, size.height * o.dy), 7, Paint()..color = const Color(0xFF1E1B4B));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
