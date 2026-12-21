import 'dart:math';
import 'models.dart';

class QuestionBank {
  static final Random _rng = Random();

  static List<BilsemQuestion> generate({
    required int count,
    String? filterTopicId,
    Set<String> excludeIds = const {},
  }) {
    final topicIds = filterTopicId != null
        ? [filterTopicId]
        : kBilsemTopics.map((t) => t.id).toList();

    final list = <BilsemQuestion>[];
    int guard = 0;
    while (list.length < count && guard < count * 8) {
      guard++;
      final tid = topicIds[_rng.nextInt(topicIds.length)];
      final q = _buildForTopic(tid, list.length + guard);
      if (excludeIds.contains(q.id) && guard < count * 4) continue;
      if (list.any((x) => x.id == q.id)) continue;
      list.add(q);
    }
    return list;
  }

  static BilsemQuestion _buildForTopic(String topicId, int seq) {
    switch (topicId) {
      case 'top_view':
        return seq.isEven ? _topViewRings(seq) : _topViewCubes(seq);
      case 'paper_fold':
        return _paperFold(seq);
      case 'memory_grid':
        return _memoryGrid(seq);
      case 'balance':
        return _balance(seq);
      case 'number_seq':
        return _numberBoxes(seq);
      case 'pattern_fill':
        return _patternCompletion(seq);
      case 'cube_face':
        return _cubeFace(seq);
      case 'cipher':
        return _cipherMatch(seq);
      case 'matrix_3x3':
      default:
        return _matrix3x3(seq);
    }
  }

  static BilsemQuestion _topViewRings(int seq) {
    const palette = [0xFFEF4444, 0xFF22C55E, 0xFF3B82F6, 0xFFEAB308];
    final rings = List<int>.from(palette)..shuffle(_rng);
    final correct = List<int>.from(rings);
    final wrong1 = List<int>.from(rings.reversed);
    final wrong2 = <int>[rings[0], rings[2], rings[1], rings[3]];
    final wrong3 = <int>[rings[1], rings[0], rings[2], rings[3]];
    final opts = <List<int>>[correct, wrong1, wrong2, wrong3]..shuffle(_rng);
    final ans = opts.indexWhere((o) => _listEq(o, correct));

    return BilsemQuestion(
      id: 'tv_ring_${seq}_${rings.join()}',
      topicId: 'top_view',
      kind: QuestionKind.topViewRings,
      prompt: 'Halka kuleye yukarıdan bakıldığında hangi görünüm oluşur?',
      hint: 'En dıştaki büyük halka en alttakidir, merkeze doğru küçülür.',
      explanation: 'Yukarıdan bakınca en alttaki geniş halka en dışta, en üstteki dar halka ortada görünür.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'rings': rings},
      optionPayloads: opts.map((o) => <String, dynamic>{'rings': o}).toList(),
    );
  }

  static BilsemQuestion _topViewCubes(int seq) {
    const colors = [0xFF38BDF8, 0xFFFACC15, 0xFF4F46E5, 0xFF22C55E, 0xFFF97316, 0xFFA855F7];
    final isL = seq % 3 == 0;
    final grid = List<int>.generate(4, (_) => colors[_rng.nextInt(colors.length)]);
    if (isL) grid[3] = 0x00000000;

    final opts = <List<int>>[List<int>.from(grid)];
    int safety = 0;
    while (opts.length < 4 && safety < 40) {
      safety++;
      final List<int> cand = List<int>.from(grid)..shuffle(_rng);
      if (!opts.any((o) => _listEq(o, cand))) opts.add(cand);
    }
    while (opts.length < 4) {
      opts.add(List<int>.from(grid));
    }
    opts.shuffle(_rng);
    final ans = opts.indexWhere((o) => _listEq(o, grid));

    return BilsemQuestion(
      id: 'tv_cube_${seq}_${grid.join()}',
      topicId: 'top_view',
      kind: QuestionKind.topViewCubes,
      prompt: '3D küp bloğuna yukarıdan bakınca hangi ızgara görünür?',
      hint: 'Her küpün üst yüzündeki rengi 2×2 karedeki yerine taşı.',
      explanation: 'Yukarıdan bakışta yalnızca her sütunun en üstündeki küpün rengi görünür.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'grid': grid, 'isL': isL},
      optionPayloads: opts.map((o) => <String, dynamic>{'grid': o, 'isL': isL}).toList(),
    );
  }

  static BilsemQuestion _balance(int seq) {
    final apple = 2 + _rng.nextInt(3);
    final pear = apple + 2 + _rng.nextInt(2);
    final correct = pear + apple;

    final set = <int>{correct};
    while (set.length < 4) {
      set.add(max(1, correct + _rng.nextInt(7) - 3));
    }
    final vals = set.toList()..shuffle(_rng);
    final ans = vals.indexOf(correct);

    return BilsemQuestion(
      id: 'bal_${seq}_${apple}_$pear',
      topicId: 'balance',
      kind: QuestionKind.balanceLines,
      prompt: 'Terazi dengede olduğuna göre ? kaç kg olmalıdır?',
      hint: 'Önce elmayı yerine koy, sonra armudu bul.',
      explanation: '🍎 = $apple kg, 🍐 = $pear kg. İkisinin toplamı $pear + $apple = $correct kg eder.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {
        'lines': [
          '🍎 = $apple kg',
          '🍐 = $pear kg',
          '🍎 + 🍐 = ? kg',
        ],
      },
      optionPayloads: vals.map((v) => <String, dynamic>{'text': '$v kg'}).toList(),
    );
  }

  static BilsemQuestion _numberBoxes(int seq) {
    final start = 2 + _rng.nextInt(6);
    final step0 = 2 + _rng.nextInt(3);
    final inc = 1 + _rng.nextInt(2);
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

    final set = <int>{answer};
    while (set.length < 4) {
      set.add(max(1, answer + _rng.nextInt(9) - 4));
    }
    final vals = set.toList()..shuffle(_rng);
    final ans = vals.indexOf(answer);

    return BilsemQuestion(
      id: 'seq_${seq}_${shown.join("_")}',
      topicId: 'number_seq',
      kind: QuestionKind.numberBoxes,
      prompt: 'Kutucuklardaki sayı dizisinde ? yerine hangi sayı gelmelidir?',
      hint: 'Ardışık sayılar arasındaki farkın nasıl arttığına bak.',
      explanation: 'Artış miktarı her adımda +$inc büyüyor; son adım $answer.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'boxes': shown},
      optionPayloads: vals.map((v) => <String, dynamic>{'text': '$v'}).toList(),
    );
  }

  static BilsemQuestion _memoryGrid(int seq) {
    final active = <int>{};
    while (active.length < 5) {
      active.add(_rng.nextInt(16));
    }
    final opts = <Set<int>>[Set<int>.from(active)];
    while (opts.length < 4) {
      final copy = Set<int>.from(active);
      final removeIdx = copy.elementAt(_rng.nextInt(copy.length));
      copy.remove(removeIdx);
      int addIdx = _rng.nextInt(16);
      while (copy.contains(addIdx)) {
        addIdx = (addIdx + 1) % 16;
      }
      copy.add(addIdx);
      if (!opts.any((o) => o.length == copy.length && o.containsAll(copy))) {
        opts.add(copy);
      }
    }
    opts.shuffle(_rng);
    final ans = opts.indexWhere((o) => o.containsAll(active));

    return BilsemQuestion(
      id: 'mem_${seq}_${active.join("-")}',
      topicId: 'memory_grid',
      kind: QuestionKind.memoryGrid,
      prompt: 'Renkli karelerin yerini 5 sn aklında tut! Hangisi doğru tablodur?',
      hint: 'Köşedeki ve ortadaki mavi karelere odaklan.',
      explanation: '5 saniye gösterilen mavi hücrelerin birebir eşleştiği tablo doğru seçenektir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'active': active.toList()},
      optionPayloads: opts.map((o) => <String, dynamic>{'active': o.toList()}).toList(),
      isMemoryQuestion: true,
    );
  }

  static BilsemQuestion _paperFold(int seq) {
    final foldDir = seq % 3; // 0: sağa, 1: aşağı, 2: dörde katlama
    final holes = foldDir == 2
        ? <int>[0, 1, 2, 3]
        : (foldDir == 0 ? <int>[0, 1] : <int>[0, 2]);

    final opts = <List<int>>[
      holes,
      <int>[1, 3],
      <int>[2, 3],
      <int>[0, 3],
    ];
    final unique = <List<int>>[];
    for (final o in opts) {
      if (!unique.any((u) => _listEq(u, o))) unique.add(o);
    }
    unique.shuffle(_rng);
    final ans = unique.indexWhere((u) => _listEq(u, holes));

    return BilsemQuestion(
      id: 'fold_${seq}_$foldDir',
      topicId: 'paper_fold',
      kind: QuestionKind.paperFold,
      prompt: foldDir == 2
          ? 'Kağıt önce sağa, sonra aşağı katlanıp delindi. Açılınca hangisi oluşur?'
          : (foldDir == 0
              ? 'Kağıt ortadan sağa katlanıp delindi. Açılınca delikler nerede olur?'
              : 'Kağıt ortadan aşağı katlanıp delindi. Açılınca delikler nerede olur?'),
      hint: 'Kesik kat çizgisinin diğer tarafına simetri al.',
      explanation: 'Kağıt katlandığı eksenden açıldığında her delik karşı tarafa ayna gibi kopyalanır.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'foldDir': foldDir},
      optionPayloads: unique.map((u) => <String, dynamic>{'holes': u}).toList(),
    );
  }

  static BilsemQuestion _patternCompletion(int seq) {
    const bgColors = [0xFFF472B6, 0xFFFACC15, 0xFF2DD4BF, 0xFF60A5FA];
    const iconColors = [0xFF7C3AED, 0xFFEF4444, 0xFF059669, 0xFF1D4ED8];
    // 4x4 tam desen oluştur, sağ alt 2x2 (? bölgesi) şıklarda sorulacak
    final fullBg = List.generate(16, (i) => bgColors[((i ~/ 4) + (i % 4) + seq) % 4]);
    final fullIc = List.generate(16, (i) => iconColors[((i ~/ 4) * 2 + (i % 4) + seq) % 4]);

    final targetIdx = [10, 11, 14, 15];
    final correct = targetIdx.map((k) => <int>[fullBg[k], fullIc[k]]).toList();
    final w1 = <List<int>>[correct[1], correct[0], correct[2], correct[3]];
    final w2 = <List<int>>[correct[0], correct[2], correct[1], correct[3]];
    final w3 = <List<int>>[correct[3], correct[2], correct[1], correct[0]];
    final opts = <List<List<int>>>[correct, w1, w2, w3]..shuffle(_rng);
    final ans = opts.indexWhere((o) => _deepEq(o, correct));

    return BilsemQuestion(
      id: 'pat_${seq}_${correct.hashCode}',
      topicId: 'pattern_fill',
      kind: QuestionKind.patternCompletion,
      prompt: 'Büyük desende ? ile kesilen 2×2 parça hangisidir?',
      hint: 'Sol ve üst komşu karelerin renk ve simge sırasını devam ettir.',
      explanation: 'Kesik 2×2 boşlukta zemin ve simge rengi sırasını birebir sürdüren parça doğrudur.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'fullBg': fullBg, 'fullIc': fullIc},
      optionPayloads: opts.map((o) => <String, dynamic>{'cells': o}).toList(),
    );
  }

  static BilsemQuestion _cubeFace(int seq) {
    const palette = [0xFF8B5CF6, 0xFF14B8A6, 0xFFFACC15, 0xFFF87171];
    const topColor = 0xFF38BDF8;
    final cycle = List<int>.from(palette)..shuffle(_rng);
    // 3 küp: [left, right] -> 4. küp: [?, right]
    final answer = cycle[3];
    final opts = List<int>.from(palette)..shuffle(_rng);
    final ans = opts.indexOf(answer);

    return BilsemQuestion(
      id: 'cube_${seq}_$answer',
      topicId: 'cube_face',
      kind: QuestionKind.cubeFace,
      prompt: 'Üst yüz aynı kalıyor. Son küpteki ? yüzünün rengi nedir?',
      hint: 'Küp saat yönünde döndükçe sağdaki renk bir sonraki küpte sola geçer.',
      explanation: 'Küpün üst yüzü mavi sabit kalır; yan yüz sırası döndüğünde ? yüzü doğru renge gelir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'top': topColor, 'cycle': cycle},
      optionPayloads: opts.map((c) => <String, dynamic>{'color': c}).toList(),
    );
  }

  static BilsemQuestion _cipherMatch(int seq) {
    final digits = ['7', '1', '4', '9', '3', '6']..shuffle(_rng);
    final k = digits[0], u = digits[1], m = digits[2];
    final target = '$u$k$m';
    final wrongs = {'$k$m$u', '$m$k$u', '$k$u$m'}..remove(target);
    final opts = [target, ...wrongs.take(3)]..shuffle(_rng);
    final ans = opts.indexOf(target);

    return BilsemQuestion(
      id: 'cip_${seq}_$k$u$m',
      topicId: 'cipher',
      kind: QuestionKind.cipherMatch,
      prompt: 'Şifreyi çöz: UKM sözcüğünün karşılığı hangisidir?',
      hint: 'K=$k, U=$u, M=$m eşleşmesini sırayla yerleştir.',
      explanation: 'K=$k, U=$u, M=$m olduğundan UKM = $target.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {
        'pairs': [
          ['KUM', '$k$u$m'],
          ['KMU', '$k$m$u'],
          ['MUK', '$m$u$k'],
        ],
        'target': 'UKM',
      },
      optionPayloads: opts.map((o) => <String, dynamic>{'text': o}).toList(),
    );
  }

  static BilsemQuestion _matrix3x3(int seq) {
    const fillColor = 0xFF14B8A6;
    final cells = List.generate(
      9,
      (i) => List<int>.generate(4, (j) => (i + j + seq) % 3 == 0 ? 1 : 0),
    );
    final target = cells[8];
    final wrongs = <List<int>>[
      target.reversed.toList(),
      <int>[target[1], target[0], target[3], target[2]],
      <int>[1, 1, 1, 1],
    ];
    final opts = <List<int>>[target, ...wrongs]..shuffle(_rng);
    final ans = opts.indexWhere((o) => _listEq(o, target));

    return BilsemQuestion(
      id: 'mat_${seq}_${target.join()}',
      topicId: 'matrix_3x3',
      kind: QuestionKind.matrix3x3,
      prompt: '3×3 matristeki ? yerine hangi 2×2 bölmeli kutu gelmelidir?',
      hint: 'Satır ve sütundaki dolu çeyrekleri karşılaştır.',
      explanation: 'Matris kuralına göre sağ alttaki kutunun çeyrek doluluk düzeni eşleşir.',
      optionLabels: ['A', 'B', 'C', 'D'],
      correctIndex: ans,
      payload: {'cells': cells, 'color': fillColor},
      optionPayloads: opts.map((o) => <String, dynamic>{'sub': o, 'color': fillColor}).toList(),
    );
  }

  static bool _listEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _deepEq(List<List<int>> a, List<List<int>> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (!_listEq(a[i], b[i])) return false;
    }
    return true;
  }
}
