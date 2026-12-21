import 'dart:convert';
import 'dart:math';
import 'models.dart';

class QuestionBank {
  static final Random _rng = Random();

  static const Map<String, List<QuestionKind>> _topicKinds = {
    'top_view': [QuestionKind.topViewRings, QuestionKind.topViewCubes, QuestionKind.cubeCount],
    'shadow': [QuestionKind.shadowLayers],
    'paper_fold': [QuestionKind.paperFold, QuestionKind.mirrorSymmetry],
    'memory_grid': [QuestionKind.memoryGrid],
    'matrix': [QuestionKind.matrixOverlay, QuestionKind.matrix3x3],
    'logic_shapes': [
      QuestionKind.oddOneOut,
      QuestionKind.arrowRotation,
      QuestionKind.frameTransform,
    ],
    'rotation': [QuestionKind.shapeRotationRule, QuestionKind.cubeFace],
    'pattern_fill': [QuestionKind.patternCompletion, QuestionKind.partWhole],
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

    // Dengeli tur (round-robin)
    final schedule = <QuestionKind>[];
    while (schedule.length < count) {
      final batch = List<QuestionKind>.from(poolKinds)..shuffle(_rng);
      schedule.addAll(batch);
    }
    final selectedKinds = schedule.take(count).toList();

    final list = <BilsemQuestion>[];
    final usedFingerprints = <String>{...excludeIds};
    // Sınav içi alt-şablon sayacı: aynı tip tekrar geldiğinde farklı alt-şablon zorunlu
    final variantCounter = <QuestionKind, int>{};

    for (int i = 0; i < selectedKinds.length; i++) {
      final diff = fixedDifficulty ?? _progressiveDifficulty(i, count);
      final kind = selectedKinds[i];
      final vIdx = variantCounter[kind] ?? 0;
      variantCounter[kind] = vIdx + 1;

      BilsemQuestion q = _buildKind(kind, diff, vIdx);
      int retries = 0;
      while (usedFingerprints.contains(q.id) && retries < 12) {
        retries++;
        q = _buildKind(kind, diff, vIdx + retries);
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

  static BilsemQuestion _buildKind(QuestionKind kind, Difficulty diff, int variant) {
    switch (kind) {
      case QuestionKind.topViewRings:
        return _topViewRings(diff, variant);
      case QuestionKind.topViewCubes:
        return _topViewCubes(diff, variant);
      case QuestionKind.cubeCount:
        return _cubeCount(diff, variant);
      case QuestionKind.shadowLayers:
        return _shadowLayers(diff, variant);
      case QuestionKind.paperFold:
        return _paperFold(diff, variant);
      case QuestionKind.mirrorSymmetry:
        return _mirrorSymmetry(diff, variant);
      case QuestionKind.memoryGrid:
        return _memoryGrid(diff, variant);
      case QuestionKind.matrix3x3:
        return _matrix3x3(diff, variant);
      case QuestionKind.matrixOverlay:
        return _matrixOverlay(diff, variant);
      case QuestionKind.oddOneOut:
        return _oddOneOut(diff, variant);
      case QuestionKind.arrowRotation:
        return _arrowRotation(diff, variant);
      case QuestionKind.frameTransform:
        return _frameTransform(diff, variant);
      case QuestionKind.shapeRotationRule:
        return _shapeRotationRule(diff, variant);
      case QuestionKind.cubeFace:
        return _cubeFace(diff, variant);
      case QuestionKind.patternCompletion:
        return _patternCompletion(diff, variant);
      case QuestionKind.partWhole:
        return _partWhole(diff, variant);
      case QuestionKind.balanceLines:
        return _balance(diff, variant);
      case QuestionKind.numberBoxes:
        return _numberBoxes(diff, variant);
      case QuestionKind.cipherMatch:
        return _cipherMatch(diff, variant);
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

  // 1. Halka Kule (3, 4 veya 5 halkalı)
  static BilsemQuestion _topViewRings(Difficulty diff, int variant) {
    const palette = [0xFFEF4444, 0xFF22C55E, 0xFF3B82F6, 0xFFEAB308, 0xFFA855F7, 0xFFF97316];
    final count = diff == Difficulty.easy ? 3 : (diff == Difficulty.medium ? 4 : 5);
    final pool = List<int>.from(palette)..shuffle(_rng);
    final rings = pool.take(count).toList();

    final candidates = <OptionPayload>[];
    for (int k = 0; k < 30; k++) {
      final perm = List<int>.from(rings)..shuffle(_rng);
      candidates.add({'rings': perm});
    }
    final (opts, ans) = _packUniqueOptions({'rings': rings}, candidates);

    return BilsemQuestion(
      id: 'tv_ring_${count}_${rings.join("_")}',
      topicId: 'top_view',
      kind: QuestionKind.topViewRings,
      difficulty: diff,
      prompt: 'Yandan görünen $count halkalı kuleye yukarıdan bakınca hangisi görünür?',
      hint: 'En alttaki geniş halka en dışta, en üstteki dar halka tam ortada olur.',
      explanation: 'Yukarıdan bakıldığında en alttaki geniş halka en dış çemberi, en üstteki küçük halka ise en iç çemberi oluşturur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'rings': rings},
      optionPayloads: opts,
    );
  }

  // 2. 3D Küp Bloğu Üstten Görünüm
  static BilsemQuestion _topViewCubes(Difficulty diff, int variant) {
    const colors = [0xFF38BDF8, 0xFFFACC15, 0xFF4F46E5, 0xFF22C55E, 0xFFF97316, 0xFFEC4899];
    final picked = List<int>.from(colors)..shuffle(_rng);
    final grid = picked.take(4).toList();
    if (variant % 2 == 1 || diff != Difficulty.easy) {
      grid[_rng.nextInt(4)] = 0x00000000;
    }

    final candidates = <OptionPayload>[];
    for (int k = 0; k < 30; k++) {
      final cand = List<int>.from(grid)..shuffle(_rng);
      candidates.add({'grid': cand});
    }
    final (opts, ans) = _packUniqueOptions({'grid': grid}, candidates);

    return BilsemQuestion(
      id: 'tv_cube_${grid.map((e) => e == 0 ? 0 : 1).join()}_${grid.first}',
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

  // 3. YENİ: 3D Küp Sayma (3x3 taban, 1-3 kat yükseklik haritası)
  static BilsemQuestion _cubeCount(Difficulty diff, int variant) {
    final maxH = diff == Difficulty.easy ? 2 : 3;
    final heights = List<int>.filled(9, 0);
    final activeCols = diff == Difficulty.easy ? 4 : (diff == Difficulty.medium ? 5 : 6);
    final indices = List<int>.generate(9, (i) => i)..shuffle(_rng);
    int total = 0;
    for (int i = 0; i < activeCols; i++) {
      final h = 1 + _rng.nextInt(maxH);
      heights[indices[i]] = h;
      total += h;
    }
    const palette = [0xFF38BDF8, 0xFFA855F7, 0xFF22C55E, 0xFFF97316];
    final cubeColor = palette[(variant + _rng.nextInt(palette.length)) % palette.length];

    final candidates = <OptionPayload>[
      {'text': '${total + 1} küp'},
      {'text': '${max(1, total - 1)} küp'},
      {'text': '${total + 2} küp'},
      {'text': '${max(1, total - 2)} küp'},
      {'text': '${total + 3} küp'},
    ]..shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'text': '$total küp'}, candidates);

    return BilsemQuestion(
      id: 'ccnt_${heights.join()}',
      topicId: 'top_view',
      kind: QuestionKind.cubeCount,
      difficulty: diff,
      prompt: 'Bu 3D yapıda gizli olanlar dahil toplam kaç tane birim küp vardır?',
      hint: 'Üstteki küplerin altında onları taşıyan gizli küpleri de saymayı unutma.',
      explanation: 'Her sütundaki üst üste dizilmiş küpleri (altta görünmeyenler dahil) topladığımızda toplam $total küp eder.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'heights': heights, 'color': cubeColor},
      optionPayloads: opts,
    );
  }

  // 4. Gölge Eşleştirme (4 FARKLI SAHNE: 0=Tüpler, 1=Roket, 2=Robot, 3=Kale)
  static BilsemQuestion _shadowLayers(Difficulty diff, int variant) {
    const vivid = [0xFFC084FC, 0xFFD9E021, 0xFFEA580C, 0xFF38BDF8, 0xFF22C55E, 0xFFF43F5E];
    final scene = variant % 4;
    final partCount = 8;
    final mask = List<bool>.generate(partCount, (_) => _rng.nextBool());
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
      partCount,
      (i) => mask[i] ? vivid[(i + variant + _rng.nextInt(vivid.length)) % vivid.length] : 0xFFFFFFFF,
    );

    final correctMask = mask.map((b) => b ? 1 : 0).toList();
    final candidates = <OptionPayload>[];
    final flips = diff == Difficulty.hard ? 1 : 2;
    for (int k = 0; k < 30; k++) {
      final m = List<int>.from(correctMask);
      for (int f = 0; f < flips; f++) {
        final idx = _rng.nextInt(partCount);
        m[idx] = m[idx] == 1 ? 0 : 1;
      }
      candidates.add({'scene': scene, 'mask': m});
    }
    final (opts, ans) = _packUniqueOptions({'scene': scene, 'mask': correctMask}, candidates);
    const sceneNames = ['şeklin', 'roketin', 'robotun', 'kalenin'];

    return BilsemQuestion(
      id: 'shd_${scene}_${correctMask.join()}',
      topicId: 'shadow',
      kind: QuestionKind.shadowLayers,
      difficulty: diff,
      prompt: 'Bu ${sceneNames[scene]} gölgesi hangisidir?',
      hint: 'Renkli tüm parçalar siyaha, beyaz kalan parçalar ise beyaza dönüşür.',
      explanation: 'Gölge kuralında renkli parçalar tamamen siyah, beyaz bırakılan parçalar ise beyaz kalır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'scene': scene, 'colors': pieceColors, 'mask': correctMask},
      optionPayloads: opts,
    );
  }

  // 5. Kağıt Katlama (4 farklı delik şekli: daire, kare, üçgen, yıldız)
  static BilsemQuestion _paperFold(Difficulty diff, int variant) {
    final foldDir = diff == Difficulty.easy ? (variant % 2) : (diff == Difficulty.medium ? (variant % 3) : 2);
    final holeShape = variant % 4;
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
      {'holes': [0, 1], 'holeShape': holeShape},
      {'holes': [2, 3], 'holeShape': holeShape},
      {'holes': [0, 2], 'holeShape': holeShape},
      {'holes': [1, 3], 'holeShape': holeShape},
      {'holes': [0, 3], 'holeShape': holeShape},
      {'holes': [1, 2], 'holeShape': holeShape},
      {'holes': [0, 1, 2, 3], 'holeShape': holeShape},
    ]..shuffle(_rng);

    final (opts, ans) = _packUniqueOptions({'holes': holes, 'holeShape': holeShape}, candidates);

    return BilsemQuestion(
      id: 'fold_${foldDir}_${holeShape}_${holes.join()}',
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
      payload: {'foldDir': foldDir, 'holePos': holePos, 'holeShape': holeShape},
      optionPayloads: opts,
    );
  }

  // 6. YENİ: Ayna Simetrisi (Dikey veya Yatay ayna ekseni)
  static BilsemQuestion _mirrorSymmetry(Difficulty diff, int variant) {
    final vertical = variant % 2 == 0;
    const palette = [0xFF7C3AED, 0xFF0EA5E9, 0xFF10B981, 0xFFF43F5E];
    final color = palette[variant % palette.length];
    final count = diff == Difficulty.easy ? 3 : (diff == Difficulty.medium ? 4 : 5);
    final cells = <int>{};
    while (cells.length < count) {
      cells.add(_rng.nextInt(9));
    }
    final src = cells.toList()..sort();

    List<int> mirror(List<int> list, bool vert) {
      return list.map((i) {
        final r = i ~/ 3;
        final c = i % 3;
        return vert ? (r * 3 + (2 - c)) : ((2 - r) * 3 + c);
      }).toList()
        ..sort();
    }

    final correct = mirror(src, vertical);
    final candidates = <OptionPayload>[
      {'cells': src, 'color': color},
      {'cells': mirror(src, !vertical), 'color': color},
    ];
    for (int k = 0; k < 20; k++) {
      final alt = List<int>.from(correct);
      final idx = _rng.nextInt(alt.length);
      int nv = (alt[idx] + 1 + _rng.nextInt(7)) % 9;
      while (alt.contains(nv)) {
        nv = (nv + 1) % 9;
      }
      alt[idx] = nv;
      alt.sort();
      candidates.add({'cells': alt, 'color': color});
    }
    final (opts, ans) = _packUniqueOptions({'cells': correct, 'color': color}, candidates);

    return BilsemQuestion(
      id: 'mir_${vertical ? "V" : "H"}_${src.join()}',
      topicId: 'paper_fold',
      kind: QuestionKind.mirrorSymmetry,
      difficulty: diff,
      prompt: vertical
          ? 'Şeklin dikey aynadaki yansıması hangisidir?'
          : 'Şeklin yatay aynadaki yansıması hangisidir?',
      hint: 'Aynaya yakın olan kareler yansımada da aynaya yakın kalır.',
      explanation: vertical
          ? 'Dikey aynada sol sütun sağa, sağ sütun sola geçer.'
          : 'Yatay aynada üst satır alta, alt satır üste geçer.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'cells': src, 'vertical': vertical, 'color': color},
      optionPayloads: opts,
    );
  }

  // 7. Görsel Hafıza (4x4 kareler / 5x5 yıldızlar / 6x6 köşeli mor üçgenler)
  static BilsemQuestion _memoryGrid(Difficulty diff, int variant) {
    final useTriangles = diff != Difficulty.easy && (variant % 2 == 0);
    final gridSize = useTriangles ? 6 : (diff == Difficulty.hard ? 5 : 4);
    final totalCells = gridSize * gridSize;
    final itemCount = diff == Difficulty.easy ? 3 : (diff == Difficulty.medium ? 4 : 5);

    final cells = <int>{};
    while (cells.length < itemCount) {
      cells.add(_rng.nextInt(totalCells));
    }
    final sortedCells = cells.toList()..sort();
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
      id: 'mem_${gridSize}_${useTriangles}_${sortedCells.join("-")}',
      topicId: 'memory_grid',
      kind: QuestionKind.memoryGrid,
      difficulty: diff,
      prompt: useTriangles
          ? 'Mor üçgenlerin kutu konumunu ve yönünü aklında tut! Hangisi doğrudur?'
          : 'Boyalı karelerin yerini 5 sn aklında tut! Hangisi doğru tablodur?',
      hint: 'Şekillerin hangi satır ve sütunda olduğunu sayarak kodla.',
      explanation: 'Süre bitince tablo gizlenir; gösterilen konum ve yönlerle birebir eşleşen şık doğrudur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: correct,
      optionPayloads: opts,
      isMemoryQuestion: true,
    );
  }

  // 8. 3x3 Bölmeli Matris (3 FARKLI KURAL: 0=Birleştirme OR, 1=Sadece Farklılar XOR, 2=Döndürme)
  static BilsemQuestion _matrix3x3(Difficulty diff, int variant) {
    const colors = [0xFF14B8A6, 0xFF7C3AED, 0xFF3B82F6, 0xFFEC4899];
    final fillColor = colors[variant % colors.length];
    final rule = diff == Difficulty.easy ? 0 : (variant % 3);

    final cells = <List<int>>[];
    for (int r = 0; r < 3; r++) {
      final a = List<int>.filled(4, 0);
      final b = List<int>.filled(4, 0);
      final i1 = (r + variant + _rng.nextInt(4)) % 4;
      final i2 = (i1 + 1 + _rng.nextInt(2)) % 4;
      a[i1] = 1;
      b[i2] = 1;
      if (rule == 1) {
        final shared = (i1 + 3) % 4;
        a[shared] = 1;
        b[shared] = 1;
      }
      final c = List<int>.generate(4, (j) {
        if (rule == 0) return (a[j] == 1 || b[j] == 1) ? 1 : 0;
        if (rule == 1) return (a[j] != b[j]) ? 1 : 0;
        return a[(j + 3) % 4]; // saat yönü kaydırma
      });
      if (rule == 2) {
        final bRot = List<int>.generate(4, (j) => a[(j + 3) % 4]);
        final cRot = List<int>.generate(4, (j) => bRot[(j + 3) % 4]);
        cells.addAll([a, bRot, cRot]);
      } else {
        cells.addAll([a, b, c]);
      }
    }

    final target = cells[8];
    final candidates = <OptionPayload>[];
    for (int mask = 1; mask < 16; mask++) {
      final sub = [(mask >> 0) & 1, (mask >> 1) & 1, (mask >> 2) & 1, (mask >> 3) & 1];
      candidates.add({'sub': sub, 'color': fillColor});
    }
    candidates.shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'sub': target, 'color': fillColor}, candidates);

    final hints = [
      'Her satırda ilk iki kutudaki boyalı parçalar 3. kutuda birleşiyor.',
      'Her satırda iki kutuda ORTAK olan parça silinir, farklı olanlar 3. kutuda kalır.',
      'Her satırda boyalı parça sağa doğru bir adım yer değiştiriyor.',
    ];

    return BilsemQuestion(
      id: 'mat3_${rule}_${cells[6].join()}_${cells[7].join()}',
      topicId: 'matrix',
      kind: QuestionKind.matrix3x3,
      difficulty: diff,
      prompt: '3×3 matristeki ? yerine hangi 2×2 bölmeli kutu gelmelidir?',
      hint: hints[rule],
      explanation: hints[rule],
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'cells': cells, 'color': fillColor},
      optionPayloads: opts,
    );
  }

  // 9. 3x3 Matris Üst Üste Bindirme
  static BilsemQuestion _matrixOverlay(Difficulty diff, int variant) {
    const palette = [0xFF3B82F6, 0xFFF472B6, 0xFFF97316, 0xFF22C55E, 0xFFA855F7, 0xFFEAB308];
    final cols = List<int>.from(palette)..shuffle(_rng);
    final shapes = [0, 1, 2, 3]..shuffle(_rng);

    final rows = [
      [
        {'bg': shapes[0], 'bgC': cols[0], 'fg': -1, 'fgC': 0},
        {'bg': shapes[1], 'bgC': cols[1], 'fg': -1, 'fgC': 0},
        {'bg': shapes[0], 'bgC': cols[0], 'fg': shapes[1], 'fgC': cols[1]},
      ],
      [
        {'bg': shapes[2], 'bgC': cols[2], 'fg': -1, 'fgC': 0},
        {'bg': shapes[0], 'bgC': cols[1], 'fg': -1, 'fgC': 0},
        {'bg': shapes[2], 'bgC': cols[2], 'fg': shapes[0], 'fgC': cols[1]},
      ],
      [
        {'bg': shapes[3], 'bgC': cols[3], 'fg': -1, 'fgC': 0},
        {'bg': shapes[1], 'bgC': cols[4], 'fg': -1, 'fgC': 0},
        {'bg': shapes[3], 'bgC': cols[3], 'fg': shapes[1], 'fgC': cols[4]},
      ],
    ];

    final correct = rows[2][2];
    final candidates = <OptionPayload>[
      {'bg': shapes[3], 'bgC': cols[3], 'fg': -1, 'fgC': 0},
      {'bg': shapes[3], 'bgC': cols[3], 'fg': shapes[2], 'fgC': cols[2]},
      {'bg': shapes[1], 'bgC': cols[4], 'fg': shapes[3], 'fgC': cols[3]},
      {'bg': shapes[0], 'bgC': cols[0], 'fg': shapes[1], 'fgC': cols[4]},
    ]..shuffle(_rng);

    final (opts, ans) = _packUniqueOptions(correct, candidates);

    return BilsemQuestion(
      id: 'matov_${shapes.join()}',
      topicId: 'matrix',
      kind: QuestionKind.matrixOverlay,
      difficulty: diff,
      prompt: 'Soru işaretinin yerine hangi birleşmiş şekil gelmeli?',
      hint: 'Her satırda 2. sütundaki şekil, 1. sütundaki şeklin tam üstüne geliyor.',
      explanation: 'Her satırda ikinci kutudaki şekil birinci kutudaki şeklin üzerine yerleştirilir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'rows': rows},
      optionPayloads: opts,
    );
  }

  // 10. Kuralı Bozan Hangisi? (3 FARKLI ALT-ŞABLON: 0=İç-Dış, 1=Adet Farkı, 2=Yön Farkı)
  static BilsemQuestion _oddOneOut(Difficulty diff, int variant) {
    final mode = variant % 3;
    const colors = [0xFFF472B6, 0xFFFACC15, 0xFF14B8A6, 0xFFF87171];

    if (mode == 0) {
      final oddOuter = _rng.nextInt(4);
      final oddInner = (oddOuter + 1 + _rng.nextInt(3)) % 4;
      final items = <OptionPayload>[];
      for (int s = 0; s < 4; s++) {
        items.add({'mode': 0, 'outer': s, 'inner': s == oddOuter ? oddInner : s, 'color': colors[s]});
      }
      final correct = items[oddOuter];
      final displayItems = List<OptionPayload>.from(items)..shuffle(_rng);
      final (opts, ans) = _packUniqueOptions(correct, items);

      return BilsemQuestion(
        id: 'odd_0_${oddOuter}_$oddInner',
        topicId: 'logic_shapes',
        kind: QuestionKind.oddOneOut,
        difficulty: diff,
        prompt: 'Kuralı bozan hangisi? Hangisinde içteki ve dıştaki şekil farklı?',
        hint: 'Dış çerçeve ile ortadaki küçük renkli şekli tek tek karşılaştır.',
        explanation: 'Üç kutuda içteki ve dıştaki şekil aynıdır; yalnızca doğru şıkta farklıdır.',
        optionLabels: ['A', 'B', 'C', 'D'],
        correctIndex: ans,
        payload: {'mode': 0, 'items': displayItems},
        optionPayloads: opts,
      );
    } else if (mode == 1) {
      // Adet farkı (3 kutuda aynı sayıda nokta/şekil, 1 kutuda farklı)
      final baseCount = 3 + _rng.nextInt(3);
      final oddCount = baseCount + (_rng.nextBool() ? 1 : -1);
      final items = <OptionPayload>[
        {'mode': 1, 'count': baseCount, 'shape': 0, 'color': colors[0]},
        {'mode': 1, 'count': baseCount, 'shape': 1, 'color': colors[1]},
        {'mode': 1, 'count': baseCount, 'shape': 2, 'color': colors[2]},
        {'mode': 1, 'count': oddCount, 'shape': 3, 'color': colors[3]},
      ];
      final correct = items[3];
      final displayItems = List<OptionPayload>.from(items)..shuffle(_rng);
      final (opts, ans) = _packUniqueOptions(correct, items);

      return BilsemQuestion(
        id: 'odd_1_${baseCount}_$oddCount',
        topicId: 'logic_shapes',
        kind: QuestionKind.oddOneOut,
        difficulty: diff,
        prompt: 'Diğerlerinden farklı olan (kuralı bozan) kutu hangisidir?',
        hint: 'Her kutunun içindeki şekillerin sayısını say.',
        explanation: 'Üç kutuda $baseCount adet şekil varken yalnızca doğru şıkta $oddCount adet şekil vardır.',
        optionLabels: ['A', 'B', 'C', 'D'],
        correctIndex: ans,
        payload: {'mode': 1, 'items': displayItems},
        optionPayloads: opts,
      );
    } else {
      // Yön farkı (3 ok aynı yöne, 1 ok ters/farklı yöne)
      final baseDeg = _rng.nextInt(4) * 90;
      final oddDeg = (baseDeg + 180) % 360;
      final items = <OptionPayload>[
        {'mode': 2, 'deg': baseDeg, 'color': colors[0]},
        {'mode': 2, 'deg': baseDeg, 'color': colors[1]},
        {'mode': 2, 'deg': baseDeg, 'color': colors[2]},
        {'mode': 2, 'deg': oddDeg, 'color': colors[3]},
      ];
      final correct = items[3];
      final displayItems = List<OptionPayload>.from(items)..shuffle(_rng);
      final (opts, ans) = _packUniqueOptions(correct, items);

      return BilsemQuestion(
        id: 'odd_2_${baseDeg}_$oddDeg',
        topicId: 'logic_shapes',
        kind: QuestionKind.oddOneOut,
        difficulty: diff,
        prompt: 'Hangi ok diğerlerinden farklı bir yöne bakıyor?',
        hint: 'Okların uçlarının gösterdiği yönleri karşılaştır.',
        explanation: 'Üç ok aynı yöne bakarken yalnızca doğru şıktaki ok ters yöne bakmaktadır.',
        optionLabels: ['A', 'B', 'C', 'D'],
        correctIndex: ans,
        payload: {'mode': 2, 'items': displayItems},
        optionPayloads: opts,
      );
    }
  }

  // 11. Yön / Ok Döndürme Örüntüsü
  static BilsemQuestion _arrowRotation(Difficulty diff, int variant) {
    final stepDeg = diff == Difficulty.easy ? 90 : (variant % 2 == 0 ? 45 : 135);
    final cw = variant % 2 == 0;
    final delta = cw ? stepDeg : -stepDeg;
    final startDeg = _rng.nextInt(8) * 45;
    final sequence = List<int>.generate(4, (i) => ((startDeg + i * delta) % 360 + 360) % 360);
    final normAns = ((startDeg + 4 * delta) % 360 + 360) % 360;

    final candidates = <OptionPayload>[
      {'deg': (normAns + 45) % 360},
      {'deg': (normAns + 90) % 360},
      {'deg': (normAns + 135) % 360},
      {'deg': (normAns + 180) % 360},
      {'deg': (normAns + 270) % 360},
    ]..shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'deg': normAns}, candidates);

    return BilsemQuestion(
      id: 'arr_${startDeg}_$delta',
      topicId: 'logic_shapes',
      kind: QuestionKind.arrowRotation,
      difficulty: diff,
      prompt: 'Örüntüde sırada hangi yön var?',
      hint: 'Ok her adımda aynı yöne eşit açıyla dönüyor.',
      explanation: 'Ok her kutuda ${cw ? "saat yönünde" : "saat yönünün tersine"} $stepDeg° dönmektedir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'seq': sequence},
      optionPayloads: opts,
    );
  }

  // 12. Çerçeve Dönüşüm İlişkisi
  static BilsemQuestion _frameTransform(Difficulty diff, int variant) {
    final removeFrame = variant % 2 == 0;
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
      id: 'frm_${topShape}_${botShape}_$removeFrame',
      topicId: 'logic_shapes',
      kind: QuestionKind.frameTransform,
      difficulty: diff,
      prompt: 'İlk satırdaki çerçeve kuralını alttaki görsele uygula.',
      hint: 'Üstteki şeklin rengi aynı kalıyor, yalnızca dışındaki çerçeve değişiyor.',
      explanation: removeFrame
          ? 'İlk satırda şeklin etrafındaki çerçeve kaldırıldığı için alttaki şekil de çerçevesiz olmalıdır.'
          : 'İlk satırda şekle çerçeve eklendiği için alttaki şekil de çerçeveli olmalıdır.',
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

  // 13. Şekil Döndürme & Renk Kuralı (3 farklı şekil: L, Köşeli Üçgen, T-şekli)
  static BilsemQuestion _shapeRotationRule(Difficulty diff, int variant) {
    const colors = [
      (0xFFEA580C, 'Turuncu'),
      (0xFF2563EB, 'Mavi'),
      (0xFF16A34A, 'Yeşil'),
      (0xFF9333EA, 'Mor'),
    ];
    final shapeType = variant % 3;
    final startDeg = _rng.nextInt(4) * 90;
    final addDeg = diff == Difficulty.easy ? 90 : (diff == Difficulty.medium ? 180 : 270);
    final startColorIdx = _rng.nextInt(colors.length);
    final targetColorIdx = (startColorIdx + 1 + _rng.nextInt(colors.length - 1)) % colors.length;
    final targetDeg = (startDeg + addDeg) % 360;

    final correct = {'shapeType': shapeType, 'deg': targetDeg, 'color': colors[targetColorIdx].$1};
    final candidates = <OptionPayload>[
      {'shapeType': shapeType, 'deg': (targetDeg + 90) % 360, 'color': colors[targetColorIdx].$1},
      {'shapeType': shapeType, 'deg': (targetDeg + 180) % 360, 'color': colors[targetColorIdx].$1},
      {'shapeType': shapeType, 'deg': targetDeg, 'color': colors[startColorIdx].$1},
      {'shapeType': (shapeType + 1) % 3, 'deg': targetDeg, 'color': colors[targetColorIdx].$1},
    ]..shuffle(_rng);

    final (opts, ans) = _packUniqueOptions(correct, candidates);

    return BilsemQuestion(
      id: 'rot_${shapeType}_${startDeg}_$addDeg',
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

  // 14. 3D Küp Yüzü Döndürme
  static BilsemQuestion _cubeFace(Difficulty diff, int variant) {
    const palette = [0xFF8B5CF6, 0xFF14B8A6, 0xFFFACC15, 0xFFF87171];
    const topColor = 0xFF38BDF8;
    final cycle = List<int>.from(palette)..shuffle(_rng);
    final answer = cycle[3];
    final candidates = palette.map((c) => <String, dynamic>{'color': c}).toList();
    final (opts, ans) = _packUniqueOptions({'color': answer}, candidates);

    return BilsemQuestion(
      id: 'cube_${cycle.join("_")}',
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

  // 15. Desen Tamamlama (4 farklı ikon motifi: elmas, yıldız, daire, kalp)
  static BilsemQuestion _patternCompletion(Difficulty diff, int variant) {
    const bgColors = [0xFFF472B6, 0xFFFACC15, 0xFF2DD4BF, 0xFF60A5FA];
    const iconColors = [0xFF7C3AED, 0xFFEF4444, 0xFF059669, 0xFF1D4ED8];
    final motif = variant % 4;
    final shift = variant + _rng.nextInt(4);
    final fullBg = List.generate(16, (i) => bgColors[((i ~/ 4) + (i % 4) + shift) % 4]);
    final fullIc = List.generate(16, (i) => iconColors[((i ~/ 4) * 2 + (i % 4) + shift) % 4]);

    final targetIdx = [10, 11, 14, 15];
    final correctCells = targetIdx.map((k) => <int>[fullBg[k], fullIc[k]]).toList();
    final candidates = <OptionPayload>[
      {'motif': motif, 'cells': [correctCells[1], correctCells[0], correctCells[2], correctCells[3]]},
      {'motif': motif, 'cells': [correctCells[0], correctCells[2], correctCells[1], correctCells[3]]},
      {'motif': motif, 'cells': [correctCells[3], correctCells[2], correctCells[1], correctCells[0]]},
      {'motif': motif, 'cells': [correctCells[2], correctCells[3], correctCells[0], correctCells[1]]},
    ]..shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'motif': motif, 'cells': correctCells}, candidates);

    return BilsemQuestion(
      id: 'pat_${motif}_$shift',
      topicId: 'pattern_fill',
      kind: QuestionKind.patternCompletion,
      difficulty: diff,
      prompt: 'Büyük desende ? ile kesilen 2×2 parça hangisidir?',
      hint: 'Sol ve üst komşu karelerin renk sırasını takip et.',
      explanation: 'Tablodaki çapraz renk düzeni devam ettirildiğinde boşluğa tam oturan 2×2 parça doğru şıktır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'motif': motif, 'fullBg': fullBg, 'fullIc': fullIc},
      optionPayloads: opts,
    );
  }

  // 16. YENİ: Parça-Bütün (Tam kareyi 9 hücreden hangisi tamamlar?)
  static BilsemQuestion _partWhole(Difficulty diff, int variant) {
    const palette = [0xFF7C3AED, 0xFF0EA5E9, 0xFFF97316, 0xFF10B981];
    final color = palette[variant % palette.length];
    final missingCount = diff == Difficulty.easy ? 3 : (diff == Difficulty.medium ? 4 : 5);
    final all = List<int>.generate(9, (i) => i)..shuffle(_rng);
    final missing = all.take(missingCount).toList()..sort();
    final present = all.skip(missingCount).toList()..sort();

    final candidates = <OptionPayload>[];
    for (int k = 0; k < 25; k++) {
      final alt = List<int>.from(missing);
      final idx = _rng.nextInt(alt.length);
      int nv = _rng.nextInt(9);
      while (alt.contains(nv)) {
        nv = (nv + 1) % 9;
      }
      alt[idx] = nv;
      alt.sort();
      candidates.add({'cells': alt, 'color': color});
    }
    final (opts, ans) = _packUniqueOptions({'cells': missing, 'color': color}, candidates);

    return BilsemQuestion(
      id: 'pw_${missing.join()}',
      topicId: 'pattern_fill',
      kind: QuestionKind.partWhole,
      difficulty: diff,
      prompt: 'Bu parçayı tam 3×3 kareye tamamlayan eksik parça hangisidir?',
      hint: 'Şekildeki boş (beyaz) karelerin yerlerini şıklardaki renkli karelerle eşleştir.',
      explanation: 'Mevcut parçadaki boş kareleri tam olarak dolduran parça doğru seçenektir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'cells': present, 'color': color},
      optionPayloads: opts,
    );
  }

  // 17. Terazi & Denge (8 farklı nesne seti + 4 farklı denklem yapısı)
  static BilsemQuestion _balance(Difficulty diff, int variant) {
    const themes = [
      ('🍎', '🍐'), ('🚀', '🛸'), ('🐶', '🐱'), ('⚽', '🏀'),
      ('🌟', '🌙'), ('🚗', '🚌'), ('🍓', '🍌'), ('🧸', '🎈'),
    ];
    final pair = themes[variant % themes.length];
    final eqType = diff == Difficulty.easy ? 0 : (variant % 4);
    final a = 2 + _rng.nextInt(6);
    final b = a + 2 + _rng.nextInt(5);

    int correct;
    List<String> lines;
    if (eqType == 0) {
      correct = a + b;
      lines = ['${pair.$1} = $a kg', '${pair.$2} = $b kg', '${pair.$1} + ${pair.$2} = ? kg'];
    } else if (eqType == 1) {
      correct = a * 2 + b;
      lines = ['${pair.$1} = $a kg', '${pair.$2} = $b kg', '${pair.$1} + ${pair.$1} + ${pair.$2} = ? kg'];
    } else if (eqType == 2) {
      correct = b * 2 - a;
      lines = ['${pair.$1} = $a kg', '${pair.$2} = $b kg', '${pair.$2} + ${pair.$2} - ${pair.$1} = ? kg'];
    } else {
      correct = a + b;
      lines = ['${pair.$1} + ${pair.$1} = ${a * 2} kg', '${pair.$2} = $b kg', '${pair.$1} + ${pair.$2} = ? kg'];
    }

    final candidates = <OptionPayload>[];
    for (int d = -4; d <= 5; d++) {
      if (d == 0) continue;
      candidates.add({'text': '${max(1, correct + d)} kg'});
    }
    candidates.shuffle(_rng);
    final (opts, ans) = _packUniqueOptions({'text': '$correct kg'}, candidates);

    return BilsemQuestion(
      id: 'bal_${eqType}_${a}_$b',
      topicId: 'number_cipher',
      kind: QuestionKind.balanceLines,
      difficulty: diff,
      prompt: 'Terazi dengede olduğuna göre ? kaç kg olmalıdır?',
      hint: 'Her nesnenin ağırlığını bulup son satırdaki işlemi yap.',
      explanation: '${pair.$1} = $a kg ve ${pair.$2} = $b kg olduğundan son satırın sonucu $correct kg olur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'lines': lines},
      optionPayloads: opts,
    );
  }

  // 18. Sayı Dizileri (4 kural: sabit artış, sabit azalış, artan fark, x2 katlama)
  static BilsemQuestion _numberBoxes(Difficulty diff, int variant) {
    final rule = diff == Difficulty.easy ? (variant % 2) : (variant % 4);
    final nums = <int>[];
    String exp;

    if (rule == 0) {
      final start = 2 + _rng.nextInt(12);
      final step = 2 + _rng.nextInt(6);
      for (int i = 0; i < 5; i++) {
        nums.add(start + i * step);
      }
      exp = 'Sayılar her adımda +$step artıyor; sonuç ${nums.last}.';
    } else if (rule == 1) {
      final step = 2 + _rng.nextInt(5);
      final start = 25 + _rng.nextInt(20);
      for (int i = 0; i < 5; i++) {
        nums.add(start - i * step);
      }
      exp = 'Sayılar her adımda -$step azalıyor; sonuç ${nums.last}.';
    } else if (rule == 2) {
      int cur = 2 + _rng.nextInt(7);
      int step = 2 + _rng.nextInt(3);
      final inc = 1 + _rng.nextInt(2);
      nums.add(cur);
      for (int i = 0; i < 4; i++) {
        cur += step;
        nums.add(cur);
        step += inc;
      }
      exp = 'Artış miktarı her adımda +$inc büyüyor; sonuç ${nums.last}.';
    } else {
      int cur = 1 + _rng.nextInt(3);
      nums.add(cur);
      for (int i = 0; i < 4; i++) {
        cur *= 2;
        nums.add(cur);
      }
      exp = 'Her sayı bir öncekinin 2 katıdır; sonuç ${nums.last}.';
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
      id: 'seq_${rule}_${shown.join("_")}',
      topicId: 'number_cipher',
      kind: QuestionKind.numberBoxes,
      difficulty: diff,
      prompt: 'Kutucuklardaki sayı dizisinde ? yerine hangi sayı gelmelidir?',
      hint: 'Ardışık sayılar arasındaki kuralı (artış, azalış veya kat) bul.',
      explanation: exp,
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'boxes': shown},
      optionPayloads: opts,
    );
  }

  // 19. Harf-Rakam / Harf-Sembol Şifre (40+ kelime + 2 mod)
  static BilsemQuestion _cipherMatch(Difficulty diff, int variant) {
    const words3 = [
      'KAR', 'YOL', 'TAS', 'GÜL', 'BAL', 'KÖY', 'NAR', 'DAL', 'KUŞ', 'ÇAY',
      'GÖL', 'MUM', 'TOZ', 'SAZ', 'TUZ', 'KUM', 'YEL', 'GÜN', 'AYI', 'ARI',
    ];
    const words4 = [
      'KAPI', 'MASA', 'DERE', 'KALE', 'KEDİ', 'ELMA', 'KUTU', 'YILD', 'MAVİ',
      'KARA', 'SARI', 'KORO', 'LALE', 'MERT', 'RÜYA', 'DOĞA', 'ORDU', 'PİST',
    ];
    final useSymbols = variant % 2 == 1;
    final pool = diff == Difficulty.hard ? words4 : words3;
    final baseWord = pool[(variant + _rng.nextInt(pool.length)) % pool.length];
    final letters = baseWord.split('');

    final tokens = useSymbols
        ? (['▲', '●', '■', '★', '◆', '♥', '♣', '☀']..shuffle(_rng))
        : (['1', '2', '3', '4', '5', '6', '7', '8', '9']..shuffle(_rng));

    final map = <String, String>{};
    for (int i = 0; i < letters.length; i++) {
      map[letters[i]] = tokens[i];
    }

    String encode(List<String> ls) => ls.map((c) => map[c]!).join();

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
      id: 'cip_${useSymbols ? "S" : "D"}_$targetWord',
      topicId: 'number_cipher',
      kind: QuestionKind.cipherMatch,
      difficulty: diff,
      prompt: 'Şifreyi çöz: $targetWord sözcüğünün karşılığı hangisidir?',
      hint: 'Her harfin hangi ${useSymbols ? "sembole" : "rakama"} karşılık geldiğini yukarıdaki eşleşmelerden bul.',
      explanation: 'Harf eşleşmelerini ($targetWord) sırayla yerine yazdığımızda $targetCode elde edilir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'pairs': pairs, 'target': targetWord},
      optionPayloads: opts,
    );
  }
}
