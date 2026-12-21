import 'package:flutter/material.dart';
import 'models.dart';
import 'visual_painters.dart';

class QuestionVisualCard extends StatelessWidget {
  final BilsemQuestion question;
  final bool hideMemoryContent;

  const QuestionVisualCard({
    super.key,
    required this.question,
    this.hideMemoryContent = false,
  });

  static const _motifIcons = [
    Icons.diamond_rounded,
    Icons.star_rounded,
    Icons.circle,
    Icons.favorite_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    if (question.isMemoryQuestion && hideMemoryContent) {
      return Container(
        height: 160,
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
        return Column(
          children: [
            const Text('Yandan Görünüm', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF6D28D9))),
            const SizedBox(height: 4),
            SizedBox(width: 170, height: 145, child: CustomPaint(painter: RingTowerSidePainter(rings: rings))),
          ],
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
            SizedBox(width: 190, height: 155, child: CustomPaint(painter: IsoCubeBlockPainter(grid: grid))),
          ],
        );

      case QuestionKind.cubeCount:
        final heights = (question.payload['heights'] as List).cast<int>();
        final color = Color(question.payload['color'] as int? ?? 0xFF38BDF8);
        return SizedBox(
          width: 190,
          height: 160,
          child: CustomPaint(painter: CubeStackCountPainter(heights: heights, baseColor: color)),
        );

      case QuestionKind.shadowLayers:
        final scene = question.payload['scene'] as int? ?? 0;
        final colors = (question.payload['colors'] as List).cast<int>();
        final mask = (question.payload['mask'] as List).cast<int>();
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF0F172A), width: 1.5),
          ),
          child: SizedBox(
            width: 230,
            height: 140,
            child: CustomPaint(painter: ShadowScenePainter(scene: scene, colors: colors, mask: mask, isShadow: false)),
          ),
        );

      case QuestionKind.paperFold:
        final foldDir = question.payload['foldDir'] as int? ?? 0;
        final holePos = question.payload['holePos'] as int? ?? 0;
        final holeShape = question.payload['holeShape'] as int? ?? 1;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: CustomPaint(painter: PaperFoldInstructionPainter(foldDir: foldDir, holePos: holePos, holeShape: holeShape)),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED), size: 24),
            Container(
              width: 94,
              height: 94,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF7C3AED), width: 2),
              ),
              child: const Text('?', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
            ),
          ],
        );

      case QuestionKind.mirrorSymmetry:
        final cells = (question.payload['cells'] as List).cast<int>();
        final vertical = question.payload['vertical'] as bool? ?? true;
        final color = Color(question.payload['color'] as int? ?? 0xFF7C3AED);
        final gridWidget = SizedBox(width: 96, height: 96, child: CustomPaint(painter: Grid3x3CellsPainter(cells: cells, color: color)));
        final qBox = Container(
          width: 96,
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFEDE9FE),
            border: Border.all(color: const Color(0xFF7C3AED), width: 2),
          ),
          child: const Text('?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
        );
        if (vertical) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              gridWidget,
              Container(width: 4, height: 108, margin: const EdgeInsets.symmetric(horizontal: 14), color: const Color(0xFFEA580C)),
              qBox,
            ],
          );
        }
        return Column(
          children: [
            gridWidget,
            Container(height: 4, width: 116, margin: const EdgeInsets.symmetric(vertical: 10), color: const Color(0xFFEA580C)),
            qBox,
          ],
        );

      case QuestionKind.memoryGrid:
        final gridSize = question.payload['gridSize'] as int? ?? 4;
        final useTriangles = question.payload['useTriangles'] as bool? ?? false;
        final cells = (question.payload['cells'] as List).cast<int>();
        final corners = (question.payload['corners'] as List).cast<int>();
        return Center(
          child: SizedBox(
            width: 162,
            height: 162,
            child: CustomPaint(painter: MemoryGridPainter(gridSize: gridSize, useTriangles: useTriangles, cells: cells, corners: corners)),
          ),
        );

      case QuestionKind.matrix3x3:
        final cells = (question.payload['cells'] as List).map((e) => (e as List).cast<int>()).toList();
        final color = Color(question.payload['color'] as int? ?? 0xFF14B8A6);
        return Center(
          child: SizedBox(
            width: 168,
            height: 168,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 6, crossAxisSpacing: 6),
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
                return SubGrid2x2(sub: cells[i], color: color);
              },
            ),
          ),
        );

      case QuestionKind.matrixOverlay:
        final rows = question.payload['rows'] as List;
        return Center(
          child: SizedBox(
            width: 174,
            height: 174,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
              itemCount: 9,
              itemBuilder: (_, i) {
                final r = i ~/ 3;
                final c = i % 3;
                if (i == 8) {
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(border: Border.all(color: const Color(0xFF8B5CF6), width: 1.4)),
                    child: const Text('?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                  );
                }
                final cell = rows[r][c] as Map<String, dynamic>;
                return Container(
                  decoration: BoxDecoration(border: Border.all(color: const Color(0xFF8B5CF6), width: 1.4)),
                  child: CustomPaint(
                    painter: OverlayShapePainter(
                      bg: cell['bg'] as int,
                      bgColor: Color(cell['bgC'] as int),
                      fg: cell['fg'] as int,
                      fgColor: Color(cell['fgC'] as int),
                    ),
                  ),
                );
              },
            ),
          ),
        );

      case QuestionKind.oddOneOut:
        final items = question.payload['items'] as List;
        final mode = question.payload['mode'] as int? ?? 0;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: items.map((raw) {
            final it = raw as Map<String, dynamic>;
            return Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC4B5FD), width: 1.5),
              ),
              child: CustomPaint(
                painter: mode == 0
                    ? InnerOuterShapePainter(outer: it['outer'] as int, inner: it['inner'] as int, innerColor: Color(it['color'] as int))
                    : (mode == 1
                        ? ShapeCountPainter(count: it['count'] as int, shape: it['shape'] as int, color: Color(it['color'] as int))
                        : ArrowDirectionPainter(deg: it['deg'] as int, color: Color(it['color'] as int))),
              ),
            );
          }).toList(),
        );

      case QuestionKind.arrowRotation:
        final seq = (question.payload['seq'] as List).cast<int>();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ...seq.map(
              (deg) => Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFC4B5FD), width: 1.5),
                ),
                child: CustomPaint(painter: ArrowDirectionPainter(deg: deg)),
              ),
            ),
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF7C3AED), width: 2),
              ),
              child: const Text('?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
            ),
          ],
        );

      case QuestionKind.frameTransform:
        final topShape = question.payload['topShape'] as int;
        final topColor = Color(question.payload['topColor'] as int);
        final botShape = question.payload['botShape'] as int;
        final botColor = Color(question.payload['botColor'] as int);
        final removeFrame = question.payload['removeFrame'] as bool;
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _FrameBox(shape: topShape, color: topColor, framed: removeFrame),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED), size: 28)),
                _FrameBox(shape: topShape, color: topColor, framed: !removeFrame),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _FrameBox(shape: botShape, color: botColor, framed: removeFrame),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED), size: 28)),
                Container(
                  width: 78,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF7C3AED), width: 2),
                  ),
                  child: const Text('?', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                ),
              ],
            ),
          ],
        );

      case QuestionKind.shapeRotationRule:
        final shapeType = question.payload['shapeType'] as int;
        final startDeg = question.payload['startDeg'] as int;
        final startColor = Color(question.payload['startColor'] as int);
        final addDeg = question.payload['addDeg'] as int;
        final targetColorName = question.payload['targetColorName'] as String;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFC4B5FD), width: 2),
              ),
              child: CustomPaint(painter: RotatingLShapePainter(shapeType: shapeType, deg: startDeg, color: startColor)),
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                const Icon(Icons.rotate_right_rounded, color: Color(0xFF7C3AED), size: 28),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(10)),
                  child: Text('+$addDeg° • $targetColorName', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF5B21B6))),
                ),
              ],
            ),
          ],
        );

      case QuestionKind.cubeFace:
        final top = Color(question.payload['top'] as int? ?? 0xFF38BDF8);
        final cycle = (question.payload['cycle'] as List).cast<int>();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SingleIsoCube(top: top, left: Color(cycle[0]), right: Color(cycle[1]), askLeft: false),
            SingleIsoCube(top: top, left: Color(cycle[1]), right: Color(cycle[2]), askLeft: false),
            SingleIsoCube(top: top, left: Color(cycle[2]), right: Color(cycle[3]), askLeft: false),
            SingleIsoCube(top: top, left: Colors.white, right: Color(cycle[0]), askLeft: true),
          ],
        );

      case QuestionKind.patternCompletion:
        final fullBg = (question.payload['fullBg'] as List).cast<int>();
        final fullIc = (question.payload['fullIc'] as List).cast<int>();
        final motif = question.payload['motif'] as int? ?? 0;
        final iconData = _motifIcons[motif % _motifIcons.length];
        return Center(
          child: SizedBox(
            width: 172,
            height: 172,
            child: Stack(
              children: [
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
                  itemCount: 16,
                  itemBuilder: (_, i) => Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Color(fullBg[i]), border: Border.all(color: Colors.white, width: 0.6)),
                    child: Icon(iconData, color: Color(fullIc[i]), size: 18),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: 86,
                  height: 86,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: const Color(0xFFF5F3FF), border: Border.all(color: const Color(0xFF7C3AED), width: 3)),
                    child: const Text('?', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                  ),
                ),
              ],
            ),
          ),
        );

      case QuestionKind.partWhole:
        final cells = (question.payload['cells'] as List).cast<int>();
        final color = Color(question.payload['color'] as int? ?? 0xFF7C3AED);
        return Center(
          child: SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(painter: Grid3x3CellsPainter(cells: cells, color: color)),
          ),
        );

      case QuestionKind.balanceLines:
        final lines = (question.payload['lines'] as List).cast<String>();
        return Column(
          children: lines
              .map(
                (line) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFDDD6FE)),
                  ),
                  child: Text(line, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF3B0764))),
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
            ...boxes.map((n) => NumberBox(text: '$n', isQuestion: false)),
            const NumberBox(text: '?', isQuestion: true),
          ],
        );

      case QuestionKind.cipherMatch:
        final pairs = (question.payload['pairs'] as List).map((e) => (e as List).cast<String>()).toList();
        final target = question.payload['target'] as String? ?? '';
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
              decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(12)),
              child: Text('İstenen: $target', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
            ),
          ],
        );
    }
  }
}

class _FrameBox extends StatelessWidget {
  final int shape;
  final Color color;
  final bool framed;
  const _FrameBox({required this.shape, required this.color, required this.framed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC4B5FD), width: 1.5),
      ),
      child: CustomPaint(painter: FrameShapePainter(shape: shape, color: color, framed: framed)),
    );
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
        return SizedBox(width: 82, height: 82, child: CustomPaint(painter: RingTowerTopPainter(rings: rings)));
      case QuestionKind.topViewCubes:
        final grid = (p['grid'] as List).cast<int>();
        return SizedBox(width: 76, height: 76, child: CustomPaint(painter: CubeGridPainter(grid: grid)));
      case QuestionKind.shadowLayers:
        final scene = p['scene'] as int? ?? 0;
        final mask = (p['mask'] as List).cast<int>();
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(border: Border.all(color: const Color(0xFF94A3B8))),
          child: SizedBox(width: 96, height: 68, child: CustomPaint(painter: ShadowScenePainter(scene: scene, mask: mask, isShadow: true))),
        );
      case QuestionKind.memoryGrid:
        return SizedBox(
          width: 82,
          height: 82,
          child: CustomPaint(
            painter: MemoryGridPainter(
              gridSize: p['gridSize'] as int,
              useTriangles: p['useTriangles'] as bool,
              cells: (p['cells'] as List).cast<int>(),
              corners: (p['corners'] as List).cast<int>(),
            ),
          ),
        );
      case QuestionKind.paperFold:
        final holes = (p['holes'] as List).cast<int>();
        final holeShape = p['holeShape'] as int? ?? 1;
        return SizedBox(width: 78, height: 78, child: CustomPaint(painter: PaperHolesPainter(holes: holes, holeShape: holeShape)));
      case QuestionKind.mirrorSymmetry:
      case QuestionKind.partWhole:
        return SizedBox(
          width: 78,
          height: 78,
          child: CustomPaint(painter: Grid3x3CellsPainter(cells: (p['cells'] as List).cast<int>(), color: Color(p['color'] as int))),
        );
      case QuestionKind.matrix3x3:
        final sub = (p['sub'] as List).cast<int>();
        return SizedBox(width: 72, height: 72, child: SubGrid2x2(sub: sub, color: Color(p['color'] as int)));
      case QuestionKind.matrixOverlay:
        return SizedBox(
          width: 78,
          height: 78,
          child: CustomPaint(
            painter: OverlayShapePainter(
              bg: p['bg'] as int,
              bgColor: Color(p['bgC'] as int),
              fg: p['fg'] as int,
              fgColor: Color(p['fgC'] as int),
            ),
          ),
        );
      case QuestionKind.oddOneOut:
        final mode = p['mode'] as int? ?? 0;
        return SizedBox(
          width: 78,
          height: 78,
          child: CustomPaint(
            painter: mode == 0
                ? InnerOuterShapePainter(outer: p['outer'] as int, inner: p['inner'] as int, innerColor: Color(p['color'] as int))
                : (mode == 1
                    ? ShapeCountPainter(count: p['count'] as int, shape: p['shape'] as int, color: Color(p['color'] as int))
                    : ArrowDirectionPainter(deg: p['deg'] as int, color: Color(p['color'] as int))),
          ),
        );
      case QuestionKind.arrowRotation:
        return SizedBox(width: 70, height: 70, child: CustomPaint(painter: ArrowDirectionPainter(deg: p['deg'] as int)));
      case QuestionKind.frameTransform:
        return SizedBox(
          width: 78,
          height: 78,
          child: CustomPaint(
            painter: FrameShapePainter(shape: p['shape'] as int, color: Color(p['color'] as int), framed: p['framed'] as bool),
          ),
        );
      case QuestionKind.shapeRotationRule:
        return SizedBox(
          width: 82,
          height: 82,
          child: CustomPaint(
            painter: RotatingLShapePainter(shapeType: p['shapeType'] as int, deg: p['deg'] as int, color: Color(p['color'] as int)),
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
      case QuestionKind.patternCompletion:
        final cells = (p['cells'] as List).map((e) => (e as List).cast<int>()).toList();
        final motif = p['motif'] as int? ?? 0;
        final iconData = QuestionVisualCard._motifIcons[motif % QuestionVisualCard._motifIcons.length];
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
              child: Icon(iconData, color: Color(cells[i][1]), size: 22),
            ),
          ),
        );
      case QuestionKind.cubeCount:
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
