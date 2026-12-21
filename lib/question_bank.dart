import 'dart:convert';
import 'dart:math';
import 'models.dart';

class QuestionBank {
  static final Random _rng = Random();

  static const Map<String, List<QuestionKind>> _topicKinds = {
    'top_view': [QuestionKind.topViewRings, QuestionKind.topViewCubes],
    'shadow': [QuestionKind.shadowLayers],
    'paper_fold': [QuestionKind.paperFold],
    'memory_grid': [QuestionKind.memoryGrid],
    'matrix': [QuestionKind.matrixOverlay, QuestionKind.matrix3x3],
    'logic_shapes': [
      QuestionKind.oddOneOut,
      QuestionKind.arrowRotation,
      QuestionKind.frameTransform,
    ],
    'rotation': [QuestionKind.shapeRotationRule, QuestionKind.cubeFace],
    'pattern_fill': [QuestionKind.patternCompletion],
    'number_cipher': [
      QuestionKind.cipherMatch,
      QuestionKind.numberBoxes,
      QuestionKind.balanceLines,
    ],
  };

  static List<BilsemQuestion> generate({
    required int count,
    String? filterTopicId,
    Difficulty? fixedDifficulty,
    Set<String> excludeIds = const {},
  }) {
    final poolKinds = filterTopicId != null && _topicKinds.containsKey(filterTopicId)
        ? List<QuestionKind>.from(_topicKinds[filterTopicId]!)
        : List<QuestionKind>.from(QuestionKind.values);

    // Dengeli tur (round-robin): her soru tipinden eşit dağılım garanti
    final schedule = <QuestionKind>[];
    while (schedule.length < count) {
      final batch = List<QuestionKind>.from(poolKinds)..shuffle(_rng);
      schedule.addAll(batch);
    }
    final selectedKinds = schedule.take(count).toList();

    final list = <BilsemQuestion>[];
    final usedFingerprints = <String>{...excludeIds};

    for (int i = 0; i < selectedKinds.length; i++) {
      final diff = fixedDifficulty ?? _progressiveDifficulty(i, count);
      final kind = selectedKinds[i];
      BilsemQuestion q = _buildKind(kind, diff, i);
      int retries = 0;
      while (usedFingerprints.contains(q.id) && retries < 8) {
        retries++;
        q = _buildKind(kind, diff, i + retries * 37);
      }
      usedFingerprints.add(q.id);
      list.add(q);
    }
    return list;
  }

  static Difficulty _progressiveDifficulty(int index, int total) {
    final ratio = total <= 1 ? 0.0 : index / total;
    if (ratio < 0.34) return Difficulty.easy;
    if (ratio < 0.72) return Difficulty.medium;
    return Difficulty.hard;
  }

  static BilsemQuestion _buildKind(QuestionKind kind, Difficulty diff, int seq) {
    switch (kind) {
      case QuestionKind.topViewRings:
        return _topViewRings(diff, seq);
      case QuestionKind.topViewCubes:
        return _topViewCubes(diff, seq);
      case QuestionKind.shadowLayers:
        return _shadowLayers(diff, seq);
      case QuestionKind.paperFold:
        return _paperFold(diff, seq);
      case QuestionKind.memoryGrid:
        return _memoryGrid(diff, seq);
      case QuestionKind.matrix3x3:
        return _matrix3x3(diff, seq);
      case QuestionKind.matrixOverlay:
        return _matrixOverlay(diff, seq);
      case QuestionKind.oddOneOut:
        return _oddOneOut(diff, seq);
      case QuestionKind.arrowRotation:
        return _arrowRotation(diff, seq);
      case QuestionKind.frameTransform:
        return _frameTransform(diff, seq);
      case QuestionKind.shapeRotationRule:
        return _shapeRotationRule(diff, seq);
      case QuestionKind.cubeFace:
        return _cubeFace(diff, seq);
      case QuestionKind.patternCompletion:
        return _patternCompletion(diff, seq);
      case QuestionKind.balanceLines:
        return _balance(diff, seq);
      case QuestionKind.numberBoxes:
        return _numberBoxes(diff, seq);
      case QuestionKind.cipherMatch:
        return _cipherMatch(diff, seq);
    }
  }

  static (List<OptionPayload>, int) _packUniqueOptions(
    OptionPayload correct,
    List<OptionPayload> candidates,
  ) {
    final seen = <String>{jsonEncode(correct)};
    final result = <OptionPayload>[correct];
    for (final c in candidates) {
      final key = jsonEncode(c);
      if (!seen.contains(key)) {
        seen.add(key);
        result.add(c);
      }
      if (result.length == 4) break;
    }
    result.shuffle(_rng);
    final correctKey = jsonEncode(correct);
    final ansIdx = result.indexWhere((e) => jsonEncode(e) == correctKey);
    return (result, ansIdx);
  }

  // 1. Halka Kule (Yandan profil -> Üstten görünüm)
  static BilsemQuestion _topViewRings(Difficulty diff, int seq) {
    const palette = [0xFFEF4444, 0xFF22C55E, 0xFF3B82F6, 0xFFEAB308, 0xFFA855F7];
    final count = diff == Difficulty.easy ? 3 : 4;
    final pool = List<int>.from(palette)..shuffle(_rng);
    final rings = pool.take(count).toList(); // 0: en alt (en geniş), son: en üst (en dar)

    final candidates = <OptionPayload>[];
    for (int k = 0; k < 24; k++) {
      final perm = List<int>.from(rings)..shuffle(_rng);
      candidates.add({'rings': perm});
    }
    final (opts, ans) = _packUniqueOptions({'rings': rings}, candidates);

    return BilsemQuestion(
      id: 'tv_ring_${rings.join("_")}_$seq',
      topicId: 'top_view',
      kind: QuestionKind.topViewRings,
      difficulty: diff,
      prompt: 'Yandan görünen halka kuleye yukarıdan bakınca hangisi görünür?',
      hint: 'En alttaki geniş halka en dışta, en üstteki dar halka tam ortada olur.',
      explanation: 'Yukarıdan bakıldığında en alttaki geniş halka en dış çemberi, en üstteki küçük halka ise en içteki çemberi oluşturur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'rings': rings},
      optionPayloads: opts,
    );
  }

  // 2. 3D Küp Bloğu Üstten Görünüm
  static BilsemQuestion _topViewCubes(Difficulty diff, int seq) {
    const colors = [0xFF38BDF8, 0xFFFACC15, 0xFF4F46E5, 0xFF22C55E, 0xFFF97316, 0xFFEC4899];
    final picked = List<int>.from(colors)..shuffle(_rng);
    final grid = picked.take(4).toList();
    final isL = diff == Difficulty.easy ? false : _rng.nextBool();
    if (isL) grid[_rng.nextInt(4)] = 0x00000000;

    final candidates = <OptionPayload>[];
    for (int k = 0; k < 30; k++) {
      final cand = List<int>.from(grid)..shuffle(_rng);
      candidates.add({'grid': cand});
    }
    final (opts, ans) = _packUniqueOptions({'grid': grid}, candidates);

    return BilsemQuestion(
      id: 'tv_cube_${grid.join("_")}_$seq',
      topicId: 'top_view',
      kind: QuestionKind.topViewCubes,
      difficulty: diff,
      prompt: '3D küp bloğuna tam yukarıdan bakınca hangi renk ızgarası görünür?',
      hint: 'Her küpün üst yüzündeki rengi 2×2 karedeki kendi konumuna yerleştir.',
      explanation: 'Üstten bakışta küplerin yalnızca üst yüzleri görünür; her küpün rengi kendi köşesindeki kareye denk gelir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'grid': grid},
      optionPayloads: opts,
    );
  }

  // 3. Gölge Eşleştirme (Renkli-Beyaz Katmanlı Tüpler)
  static BilsemQuestion _shadowLayers(Difficulty diff, int seq) {
    const vivid = [0xFFC084FC, 0xFFD9E021, 0xFFEA580C, 0xFF38BDF8, 0xFF22C55E, 0xFFF43F5E];
    // 8 parça: 4 dikey tüp + 2 yatay tüp + 2 daire kapak
    final mask = List<bool>.generate(8, (_) => _rng.nextBool());
    if (mask.where((b) => b).length < 3) {
      mask[0] = true;
      mask[2] = true;
      mask[5] = true;
    }
    if (mask.where((b) => !b).length < 2) {
      mask[3] = false;
      mask[4] = false;
    }
    final pieceColors = List<int>.generate(
      8,
      (i) => mask[i] ? vivid[(i + seq + _rng.nextInt(vivid.length)) % vivid.length] : 0xFFFFFFFF,
    );

    final correctMask = mask.map((b) => b ? 1 : 0).toList();
    final candidates = <OptionPayload>[];
    final flips = diff == Difficulty.hard ? 1 : 2;
    for (int k = 0; k < 30; k++) {
      final m = List<int>.from(correctMask);
      for (int f = 0; f < flips; f++) {
        final idx = _rng.nextInt(8);
        m[idx] = m[idx] == 1 ? 0 : 1;
      }
      candidates.add({'mask': m});
    }
    final (opts, ans) = _packUniqueOptions({'mask': correctMask}, candidates);

    return BilsemQuestion(
      id: 'shd_${correctMask.join()}_$seq',
      topicId: 'shadow',
      kind: QuestionKind.shadowLayers,
      difficulty: diff,
      prompt: 'Bu şeklin gölgesi hangisidir?',
      hint: 'Renkli tüm parçalar siyaha, beyaz kalan parçalar ise beyaza dönüşür.',
      explanation: 'Gölge kuralında renkli (boyalı) tüpler ve daireler tamamen siyah, beyaz bırakılan parçalar ise beyaz kalır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'colors': pieceColors, 'mask': correctMask},
      optionPayloads: opts,
    );
  }

  // 4. Kağıt Katlama
  static BilsemQuestion _paperFold(Difficulty diff, int seq) {
    final foldDir = diff == Difficulty.easy ? 0 : (diff == Difficulty.medium ? 1 : 2);
    final holePos = _rng.nextInt(4);
    List<int> holes;
    if (foldDir == 0) {
      holes = holePos < 2 ? [0, 1] : [2, 3];
    } else if (foldDir == 1) {
      holes = holePos.isEven ? [0, 2] : [1, 3];
    } else {
      holes = [0, 1, 2, 3];
    }

    final candidates = <OptionPayload>[
      {'holes': [0, 1]},
      {'holes': [2, 3]},
      {'holes': [0, 2]},
      {'holes': [1, 3]},
      {'holes': [0, 3]},
      {'holes': [1, 2]},
      {'holes': [0, 1, 2, 3]},
    ]..shuffle(_rng);

    final (opts, ans) = _packUniqueOptions({'holes': holes}, candidates);

    return BilsemQuestion(
      id: 'fold_${foldDir}_${holes.join()}_$seq',
      topicId: 'paper_fold',
      kind: QuestionKind.paperFold,
      difficulty: diff,
      prompt: foldDir == 2
          ? 'Kağıt önce sağa, sonra aşağı katlanıp delindi. Açılınca hangisi olur?'
          : (foldDir == 0
              ? 'Kağıt ortadan sağa katlanıp delindi. Açılınca delikler nerede durur?'
              : 'Kağıt ortadan aşağı katlanıp delindi. Açılınca delikler nerede durur?'),
      hint: 'Kesik katlama çizgisinin tam karşısına ayna simetrisi al.',
      explanation: 'Katlanan kağıt açıldığında delik, kat izinin diğer tarafına simetrik olarak kopyalanır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'foldDir': foldDir, 'holePos': holePos},
      optionPayloads: opts,
    );
  }

  // 5. Görsel Hafıza (Kolay: 4x4 kareler, Orta/Zor: 6x6 köşeli mor üçgenler)
  static BilsemQuestion _memoryGrid(Difficulty diff, int seq) {
    final useTriangles = diff != Difficulty.easy;
    final gridSize = useTriangles ? 6 : 4;
    final totalCells = gridSize * gridSize;
    final itemCount = diff == Difficulty.easy ? 4 : (diff == Difficulty.medium ? 2 : 3);

    final cells = <int>{};
    while (cells.length < itemCount) {
      cells.add(_rng.nextInt(totalCells));
    }
    final sortedCells = cells.toList()..sort();
    // corner: 0 sol-üst, 1 sağ-üst, 2 sol-alt, 3 sağ-alt
    final corners = List<int>.generate(itemCount, (_) => _rng.nextInt(4));

    final correct = {
      'gridSize': gridSize,
      'useTriangles': useTriangles,
      'cells': sortedCells,
      'corners': corners,
    };

    final candidates = <OptionPayload>[];
    for (int k = 0; k < 30; k++) {
      final altCells = List<int>.from(sortedCells);
      final altCorners = List<int>.from(corners);
      final changeIdx = _rng.nextInt(itemCount);
      if (useTriangles && k.isEven) {
        altCorners[changeIdx] = (altCorners[changeIdx] + 1 + _rng.nextInt(3)) % 4;
      } else {
        int nextCell = (altCells[changeIdx] + 1 + _rng.nextInt(gridSize)) % totalCells;
        while (altCells.contains(nextCell)) {
          nextCell = (nextCell + 1) % totalCells;
        }
        altCells[changeIdx] = nextCell;
      }
      candidates.add({
        'gridSize': gridSize,
        'useTriangles': useTriangles,
        'cells': altCells,
        'corners': altCorners,
      });
    }

    final (opts, ans) = _packUniqueOptions(correct, candidates);

    return BilsemQuestion(
      id: 'mem_${gridSize}_${sortedCells.join("-")}_${corners.join()}_$seq',
      topicId: 'memory_grid',
      kind: QuestionKind.memoryGrid,
      difficulty: diff,
      prompt: useTriangles
          ? 'Mor üçgenlerin kutu konumunu ve yönünü aklında tut! Hangisi doğrudur?'
          : 'Mavi karelerin yerini 5 sn aklında tut! Hangisi doğru tablodur?',
      hint: 'Şekillerin hangi satır ve sütunda olduğunu sayarak kodla.',
      explanation: 'Süre bitince tablo gizlenir; gösterilen konum ve yönlerle birebir eşleşen şık doğrudur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: correct,
      optionPayloads: opts,
      isMemoryQuestion: true,
    );
  }

  // 6. 3x3 Bölmeli Matris (Benzersiz şık garantili)
  static BilsemQuestion _matrix3x3(Difficulty diff, int seq) {
    const colors = [0xFF14B8A6, 0xFF7C3AED, 0xFF3B82F6, 0xFFEC4899];
    final fillColor = colors[seq % colors.length];

    // Satır bazlı net birleştirme kuralı: 1. sütun OR 2. sütun = 3. sütun
    final cells = <List<int>>[];
    for (int r = 0; r < 3; r++) {
      final a = List<int>.filled(4, 0);
      final b = List<int>.filled(4, 0);
      final i1 = (r + seq) % 4;
      final i2 = (r + seq + 1 + (diff == Difficulty.hard ? 1 : 0)) % 4;
      a[i1] = 1;
      b[i2] = 1;
      if (diff == Difficulty.hard) {
        a[(i1 + 2) % 4] = 1;
      }
      final c = List<int>.generate(4, (j) => (a[j] == 1 || b[j] == 1) ? 1 : 0);
      cells.addAll([a, b, c]);
    }

    final target = cells[8];
    final candidates = <OptionPayload>[];
    for (int mask = 1; mask < 16; mask++) {
      final sub = [(mask >> 0) & 1, (mask >> 1) & 1, (mask >> 2) & 1, (mask >> 3) & 1];
      candidates.add({'sub': sub, 'color': fillColor});
    }
    candidates.shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'sub': target, 'color': fillColor}, candidates);

    return BilsemQuestion(
      id: 'mat3_${target.join()}_$seq',
      topicId: 'matrix',
      kind: QuestionKind.matrix3x3,
      difficulty: diff,
      prompt: '3×3 matristeki ? yerine hangi 2×2 bölmeli kutu gelmelidir?',
      hint: 'Her satırda ilk iki kutudaki boyalı parçalar 3. kutuda birleşiyor.',
      explanation: 'Son satırdaki 1. ve 2. kutunun boyalı çeyreklerini üst üste birleştirdiğimizde doğru seçenek oluşur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'cells': cells, 'color': fillColor},
      optionPayloads: opts,
    );
  }

  // 7. 3x3 Matris Üst Üste Bindirme (Katman / Örtme)
  static BilsemQuestion _matrixOverlay(Difficulty diff, int seq) {
    // shapes: 0 kare, 1 daire, 2 yıldız, 3 üçgen
    const palette = [0xFF3B82F6, 0xFFF472B6, 0xFFF97316, 0xFF22C55E, 0xFFA855F7, 0xFFEAB308];
    final cols = List<int>.from(palette)..shuffle(_rng);

    final s1a = 0, c1a = cols[0];
    final s1b = 1, c1b = cols[1];
    final s2a = 2, c2a = cols[2];
    final s2b = 0, c2b = cols[1];
    final s3a = diff == Difficulty.easy ? 0 : 1;
    final c3a = cols[3];
    final s3b = 1;
    final c3b = cols[1];

    final rows = [
      [
        {'bg': s1a, 'bgC': c1a, 'fg': -1, 'fgC': 0},
        {'bg': s1b, 'bgC': c1b, 'fg': -1, 'fgC': 0},
        {'bg': s1a, 'bgC': c1a, 'fg': s1b, 'fgC': c1b},
      ],
      [
        {'bg': s2a, 'bgC': c2a, 'fg': -1, 'fgC': 0},
        {'bg': s2b, 'bgC': c2b, 'fg': -1, 'fgC': 0},
        {'bg': s2a, 'bgC': c2a, 'fg': s2b, 'fgC': c2b},
      ],
      [
        {'bg': s3a, 'bgC': c3a, 'fg': -1, 'fgC': 0},
        {'bg': s3b, 'bgC': c3b, 'fg': -1, 'fgC': 0},
        {'bg': s3a, 'bgC': c3a, 'fg': s3b, 'fgC': c3b},
      ],
    ];

    final correct = rows[2][2];
    final candidates = <OptionPayload>[
      {'bg': s3a, 'bgC': c3a, 'fg': -1, 'fgC': 0},
      {'bg': s3a, 'bgC': c3a, 'fg': s2a, 'fgC': c2a},
      {'bg': s1a, 'bgC': c1a, 'fg': s1b, 'fgC': c1b},
      {'bg': s3b, 'bgC': c3b, 'fg': s3a, 'fgC': c3a},
      {'bg': 2, 'bgC': c2a, 'fg': s3b, 'fgC': c3b},
    ]..shuffle(_rng);

    final (opts, ans) = _packUniqueOptions(correct, candidates);

    return BilsemQuestion(
      id: 'matov_${s3a}_${c3a}_${c3b}_$seq',
      topicId: 'matrix',
      kind: QuestionKind.matrixOverlay,
      difficulty: diff,
      prompt: 'Soru işaretinin yerine hangi birleşmiş şekil gelmeli?',
      hint: 'Her satırda 2. sütundaki şekil, 1. sütundaki şeklin tam üstüne geliyor.',
      explanation: 'Her satırda ikinci kutudaki şekil birinci kutudaki şeklin üzerine konur; aynı boyuttaki iki daire üst üste geldiğinde üstteki alttakini örter.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'rows': rows},
      optionPayloads: opts,
    );
  }

  // 8. Kuralı Bozan Hangisi? (İç-Dış Şekil Uyumu)
  static BilsemQuestion _oddOneOut(Difficulty diff, int seq) {
    // 0 daire, 1 üçgen, 2 yıldız, 3 kare
    const colors = [0xFFF472B6, 0xFFFACC15, 0xFF14B8A6, 0xFFF87171];
    final oddOuter = _rng.nextInt(4);
    final oddInner = (oddOuter + 1 + _rng.nextInt(3)) % 4;

    final items = <OptionPayload>[];
    for (int s = 0; s < 4; s++) {
      items.add({
        'outer': s,
        'inner': s == oddOuter ? oddInner : s,
        'color': colors[s],
      });
    }
    final correct = items[oddOuter];
    final displayItems = List<OptionPayload>.from(items)..shuffle(_rng);
    final (opts, ans) = _packUniqueOptions(correct, items);

    return BilsemQuestion(
      id: 'odd_${oddOuter}_${oddInner}_$seq',
      topicId: 'logic_shapes',
      kind: QuestionKind.oddOneOut,
      difficulty: diff,
      prompt: 'Kuralı bozan hangisi? Hangisinde içteki ve dıştaki şekil farklı?',
      hint: 'Dış çerçeve ile ortadaki küçük renkli şekli tek tek karşılaştır.',
      explanation: 'Üç kutuda içteki ve dıştaki şekil aynıdır; yalnızca doğru şıkta içteki şekil dıştakinden farklıdır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'items': displayItems},
      optionPayloads: opts,
    );
  }

  // 9. Yön / Ok Döndürme Örüntüsü
  static BilsemQuestion _arrowRotation(Difficulty diff, int seq) {
    final stepDeg = diff == Difficulty.easy ? 90 : 45;
    final cw = diff == Difficulty.hard ? _rng.nextBool() : true;
    final delta = cw ? stepDeg : -stepDeg;
    final startDeg = _rng.nextInt(8) * 45;
    final sequence = List<int>.generate(4, (i) => (startDeg + i * delta) % 360);
    final answerDeg = (startDeg + 4 * delta) % 360;
    final normAns = answerDeg < 0 ? answerDeg + 360 : answerDeg;

    final candidates = <OptionPayload>[
      {'deg': (normAns + 45) % 360},
      {'deg': (normAns + 90) % 360},
      {'deg': (normAns + 135) % 360},
      {'deg': (normAns + 180) % 360},
      {'deg': (normAns + 270) % 360},
    ]..shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'deg': normAns}, candidates);

    return BilsemQuestion(
      id: 'arr_${startDeg}_${delta}_$seq',
      topicId: 'logic_shapes',
      kind: QuestionKind.arrowRotation,
      difficulty: diff,
      prompt: 'Örüntüde sırada hangi yön var?',
      hint: 'Ok her adımda aynı yöne eşit açıyla dönüyor.',
      explanation: 'Ok her kutuda ${cw ? "saat yönünde" : "saat yönünün tersine"} $stepDeg° dönmektedir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'seq': sequence.map((d) => d < 0 ? d + 360 : d).toList()},
      optionPayloads: opts,
    );
  }

  // 10. Çerçeve Dönüşüm İlişkisi
  static BilsemQuestion _frameTransform(Difficulty diff, int seq) {
    // icons: 0 yıldız, 1 çiçek, 2 kalp, 3 üçgen
    final removeFrame = _rng.nextBool();
    const colors = [0xFF38BDF8, 0xFF22C55E, 0xFFF43F5E, 0xFFA855F7];
    final topShape = _rng.nextInt(4);
    final botShape = (topShape + 1 + _rng.nextInt(3)) % 4;
    final topColor = colors[topShape];
    final botColor = colors[botShape];

    final correct = {'shape': botShape, 'color': botColor, 'framed': !removeFrame};
    final candidates = <OptionPayload>[
      {'shape': botShape, 'color': botColor, 'framed': removeFrame},
      {'shape': botShape, 'color': topColor, 'framed': !removeFrame},
      {'shape': topShape, 'color': botColor, 'framed': !removeFrame},
      {'shape': topShape, 'color': topColor, 'framed': removeFrame},
    ]..shuffle(_rng);
    final (opts, ans) = _packUniqueOptions(correct, candidates);

    return BilsemQuestion(
      id: 'frm_${topShape}_${botShape}_${removeFrame}_$seq',
      topicId: 'logic_shapes',
      kind: QuestionKind.frameTransform,
      difficulty: diff,
      prompt: 'İlk satırdaki çerçeve kuralını alttaki görsele uygula.',
      hint: 'Üstteki şeklin rengi aynı kalıyor, yalnızca dışındaki çerçeve değişiyor.',
      explanation: removeFrame
          ? 'İlk satırda şeklin etrafındaki çerçeve kaldırıldığı için alttaki şekil de çerçevesiz ve kendi renginde olmalıdır.'
          : 'İlk satırda şekle çerçeve eklendiği için alttaki şekil de çerçeveli ve kendi renginde olmalıdır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {
        'topShape': topShape,
        'topColor': topColor,
        'botShape': botShape,
        'botColor': botColor,
        'removeFrame': removeFrame,
      },
      optionPayloads: opts,
    );
  }

  // 11. Şekil Döndürme & Renk Kuralı (Görsel Başlangıç Şekliyle!)
  static BilsemQuestion _shapeRotationRule(Difficulty diff, int seq) {
    // kind: 0 L-şekli, 1 köşeli üçgen
    const colors = [
      (0xFFEA580C, 'Turuncu'),
      (0xFF2563EB, 'Mavi'),
      (0xFF16A34A, 'Yeşil'),
      (0xFF9333EA, 'Mor'),
    ];
    final shapeType = seq % 2;
    final startDeg = _rng.nextInt(4) * 90;
    final addDeg = diff == Difficulty.easy ? 90 : (diff == Difficulty.medium ? 180 : 270);
    final startColorIdx = _rng.nextInt(colors.length);
    final targetColorIdx = (startColorIdx + 1 + _rng.nextInt(colors.length - 1)) % colors.length;
    final targetDeg = (startDeg + addDeg) % 360;

    final correct = {
      'shapeType': shapeType,
      'deg': targetDeg,
      'color': colors[targetColorIdx].$1,
    };

    final candidates = <OptionPayload>[
      {'shapeType': shapeType, 'deg': (targetDeg + 90) % 360, 'color': colors[targetColorIdx].$1},
      {'shapeType': shapeType, 'deg': (targetDeg + 180) % 360, 'color': colors[targetColorIdx].$1},
      {'shapeType': shapeType, 'deg': targetDeg, 'color': colors[startColorIdx].$1},
      {'shapeType': 1 - shapeType, 'deg': targetDeg, 'color': colors[targetColorIdx].$1},
    ]..shuffle(_rng);

    final (opts, ans) = _packUniqueOptions(correct, candidates);

    return BilsemQuestion(
      id: 'rot_${shapeType}_${startDeg}_${addDeg}_${targetColorIdx}_$seq',
      topicId: 'rotation',
      kind: QuestionKind.shapeRotationRule,
      difficulty: diff,
      prompt: 'Şekli saat yönünde $addDeg° döndür ve ${colors[targetColorIdx].$2.toLowerCase()} yap:',
      hint: 'Kırmızı noktanın hangi köşeye taşındığını adım adım takip et.',
      explanation: 'Başlangıç şekli saat yönünde $addDeg° döndürülüp ${colors[targetColorIdx].$2.toLowerCase()} renge boyandığında doğru seçenek elde edilir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {
        'shapeType': shapeType,
        'startDeg': startDeg,
        'startColor': colors[startColorIdx].$1,
        'addDeg': addDeg,
        'targetColorName': colors[targetColorIdx].$2,
      },
      optionPayloads: opts,
    );
  }

  // 12. 3D Küp Yüzü Döndürme
  static BilsemQuestion _cubeFace(Difficulty diff, int seq) {
    const palette = [0xFF8B5CF6, 0xFF14B8A6, 0xFFFACC15, 0xFFF87171];
    const topColor = 0xFF38BDF8;
    final cycle = List<int>.from(palette)..shuffle(_rng);
    final answer = cycle[3];
    final candidates = palette.map((c) => <String, dynamic>{'color': c}).toList();
    final (opts, ans) = _packUniqueOptions({'color': answer}, candidates);

    return BilsemQuestion(
      id: 'cube_${cycle.join("_")}_$seq',
      topicId: 'rotation',
      kind: QuestionKind.cubeFace,
      difficulty: diff,
      prompt: 'Üst yüz aynı kalıyor. Son küpteki ? yüzünün rengi nedir?',
      hint: 'Her adımda sağdaki yüz bir sonraki küpte sol yüze geçiyor.',
      explanation: 'Küpün üst yüzü sabitken yan yüzler sırayla döner; 3. küpün sağ yüzündeki renk 4. küpün sol yüzüne (?) gelir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'top': topColor, 'cycle': cycle},
      optionPayloads: opts,
    );
  }

  // 13. Desen Tamamlama
  static BilsemQuestion _patternCompletion(Difficulty diff, int seq) {
    const bgColors = [0xFFF472B6, 0xFFFACC15, 0xFF2DD4BF, 0xFF60A5FA];
    const iconColors = [0xFF7C3AED, 0xFFEF4444, 0xFF059669, 0xFF1D4ED8];
    final shift = seq + _rng.nextInt(4);
    final fullBg = List.generate(16, (i) => bgColors[((i ~/ 4) + (i % 4) + shift) % 4]);
    final fullIc = List.generate(16, (i) => iconColors[((i ~/ 4) * 2 + (i % 4) + shift) % 4]);

    final targetIdx = [10, 11, 14, 15];
    final correctCells = targetIdx.map((k) => <int>[fullBg[k], fullIc[k]]).toList();
    final candidates = <OptionPayload>[
      {'cells': [correctCells[1], correctCells[0], correctCells[2], correctCells[3]]},
      {'cells': [correctCells[0], correctCells[2], correctCells[1], correctCells[3]]},
      {'cells': [correctCells[3], correctCells[2], correctCells[1], correctCells[0]]},
      {'cells': [correctCells[2], correctCells[3], correctCells[0], correctCells[1]]},
    ]..shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'cells': correctCells}, candidates);

    return BilsemQuestion(
      id: 'pat_${shift}_${fullBg[10]}_$seq',
      topicId: 'pattern_fill',
      kind: QuestionKind.patternCompletion,
      difficulty: diff,
      prompt: 'Büyük desende ? ile kesilen 2×2 parça hangisidir?',
      hint: 'Sol ve üst komşu karelerin renk sırasını takip et.',
      explanation: 'Tablodaki çapraz renk düzeni devam ettirildiğinde boşluğa tam oturan 2×2 parça doğru şıktır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'fullBg': fullBg, 'fullIc': fullIc},
      optionPayloads: opts,
    );
  }

  // 14. Terazi & Denge
  static BilsemQuestion _balance(Difficulty diff, int seq) {
    final apple = 2 + _rng.nextInt(diff == Difficulty.hard ? 5 : 3);
    final pear = apple + 2 + _rng.nextInt(3);
    final correct = diff == Difficulty.hard ? (pear * 2 + apple) : (pear + apple);

    final candidates = <OptionPayload>[];
    for (int d = -4; d <= 5; d++) {
      if (d == 0) continue;
      final v = max(1, correct + d);
      candidates.add({'text': '$v kg'});
    }
    candidates.shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'text': '$correct kg'}, candidates);

    final lines = diff == Difficulty.hard
        ? ['🍎 = $apple kg', '🍐 = $pear kg', '🍐 + 🍐 + 🍎 = ? kg']
        : ['🍎 = $apple kg', '🍐 = $pear kg', '🍎 + 🍐 = ? kg'];

    return BilsemQuestion(
      id: 'bal_${apple}_${pear}_${correct}_$seq',
      topicId: 'number_cipher',
      kind: QuestionKind.balanceLines,
      difficulty: diff,
      prompt: 'Terazi dengede olduğuna göre ? kaç kg olmalıdır?',
      hint: 'Verilen meyve ağırlıklarını son satırda yerine koyup topla.',
      explanation: '🍎 = $apple kg ve 🍐 = $pear kg olduğundan son satırın toplamı $correct kg olur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'lines': lines},
      optionPayloads: opts,
    );
  }

  // 15. Sayı Dizileri
  static BilsemQuestion _numberBoxes(Difficulty diff, int seq) {
    final start = 2 + _rng.nextInt(8);
    final step0 = 2 + _rng.nextInt(4);
    final inc = diff == Difficulty.easy ? 0 : (diff == Difficulty.medium ? 1 : 2);
    final nums = <int>[start];
    int cur = start;
    int step = step0;
    for (int i = 0; i < 4; i++) {
      cur += step;
      nums.add(cur);
      step += inc;
    }
    final answer = nums.last;
    final shown = nums.sublist(0, 4);

    final candidates = <OptionPayload>[];
    for (int d = -4; d <= 5; d++) {
      if (d == 0) continue;
      candidates.add({'text': '${max(1, answer + d)}'});
    }
    candidates.shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'text': '$answer'}, candidates);

    return BilsemQuestion(
      id: 'seq_${shown.join("_")}_$seq',
      topicId: 'number_cipher',
      kind: QuestionKind.numberBoxes,
      difficulty: diff,
      prompt: 'Kutucuklardaki sayı dizisinde ? yerine hangi sayı gelmelidir?',
      hint: 'Ardışık sayılar arasındaki farkı bul ve aynı kuralı devam ettir.',
      explanation: inc == 0
          ? 'Sayılar her adımda sabit +$step0 artıyor; son sayı $answer.'
          : 'Artış miktarı her adımda +$inc büyüyor; bu kurala göre ? = $answer.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'boxes': shown},
      optionPayloads: opts,
    );
  }

  // 16. Harf-Rakam Şifre (Her soruda farklı kelime ve rakam!)
  static BilsemQuestion _cipherMatch(Difficulty diff, int seq) {
    const words3 = ['KAR', 'YOL', 'TAS', 'GÜL', 'BAL', 'KÖY', 'NAR', 'DAL', 'KUŞ', 'ÇAY', 'GÖL', 'MUM'];
    const words4 = ['KAPI', 'MASA', 'DERE', 'KALE', 'KEDİ', 'ELMA', 'KUTU', 'YILD'];
    final pool = diff == Difficulty.hard ? words4 : words3;
    final baseWord = pool[(seq + _rng.nextInt(pool.length)) % pool.length];
    final letters = baseWord.split('');

    final digits = ['1', '2', '3', '4', '5', '6', '7', '8', '9']..shuffle(_rng);
    final map = <String, String>{};
    for (int i = 0; i < letters.length; i++) {
      map[letters[i]] = digits[i];
    }

    String encode(List<String> ls) => ls.map((c) => map[c]!).join();

    // 3 farklı permütasyon ipucu + 1 hedef kelime
    final perms = <List<String>>[List<String>.from(letters)];
    int guard = 0;
    while (perms.length < 4 && guard < 40) {
      guard++;
      final p = List<String>.from(letters)..shuffle(_rng);
      final w = p.join();
      if (!perms.any((x) => x.join() == w)) perms.add(p);
    }

    final pairs = perms.take(3).map((p) => [p.join(), encode(p)]).toList();
    final targetLetters = perms.last;
    final targetWord = targetLetters.join();
    final targetCode = encode(targetLetters);

    final candidates = <OptionPayload>[];
    for (int k = 0; k < 24; k++) {
      final p = List<String>.from(targetLetters)..shuffle(_rng);
      candidates.add({'text': encode(p)});
    }
    final (opts, ans) = _packUniqueOptions({'text': targetCode}, candidates);

    return BilsemQuestion(
      id: 'cip_${targetWord}_${targetCode}_$seq',
      topicId: 'number_cipher',
      kind: QuestionKind.cipherMatch,
      difficulty: diff,
      prompt: 'Şifreyi çöz: $targetWord sözcüğünün karşılığı hangisidir?',
      hint: 'Her harfin hangi rakama karşılık geldiğini yukarıdaki eşleşmelerden bul.',
      explanation: 'Harf eşleşmelerini ($targetWord) sırayla yerine yazdığımızda $targetCode elde edilir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'pairs': pairs, 'target': targetWord},
      optionPayloads: opts,
    );
  }
}
