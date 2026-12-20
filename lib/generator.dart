import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';

class QuestionGenerator {
  final Random _rng = Random();
  final Set<String> _seenSignatures = {};

  static const List<Color> palette = [
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFEA580C),
    Color(0xFF9333EA),
    Color(0xFFE11D48),
  ];

  int _pickDifficultyForIndex({required int index, required int total, required int level, required int grade}) {
    final effective = level + (grade - 1);
    final r = total <= 1 ? 1.0 : index / (total - 1);
    final roll = _rng.nextInt(100);
    if (effective <= 2) return r < 0.35 ? (roll < 65 ? 1 : 2) : (r < 0.75 ? (roll < 60 ? 2 : 3) : 3);
    if (effective <= 5) return r < 0.25 ? (roll < 40 ? 1 : 2) : (r < 0.65 ? (roll < 55 ? 2 : 3) : 3);
    return r < 0.2 ? 2 : 3;
  }

  List<QuizQuestion> generateSet({
    required int count,
    required int userLevel,
    required int grade,
    String? specificTopicId,
    MainGroup? specificGroup,
    List<String>? mistakeTopics,
  }) {
    _seenSignatures.clear();
    final List<QuizQuestion> result = [];
    List<BilsemTopic> pool = kAllTopics;
    if (mistakeTopics != null && mistakeTopics.isNotEmpty) {
      pool = mistakeTopics.map((id) => kAllTopics.firstWhere((t) => t.id == id, orElse: () => kAllTopics.first)).toList();
    } else if (specificTopicId != null) {
      pool = kAllTopics.where((t) => t.id == specificTopicId).toList();
    } else if (specificGroup != null) {
      pool = kAllTopics.where((t) => t.group == specificGroup).toList();
    }

    int guard = 0;
    while (result.length < count && guard < count * 12) {
      guard++;
      final topic = pool[_rng.nextInt(pool.length)];
      final diff = _pickDifficultyForIndex(index: result.length, total: count, level: userLevel, grade: grade);
      final q = _buildForTopic(topic, diff, grade);
      final sig = '${q.topicId}|${q.difficulty}|${q.prompt}|${q.questionVisual?.data}|${q.questionVisual?.shapeId}|${q.questionVisual?.rotationQuarter}';
      if (_seenSignatures.add(sig)) {
        result.add(q);
      }
    }
    result.sort((a, b) => a.difficulty.compareTo(b.difficulty));
    return result;
  }

  QuizQuestion _buildForTopic(BilsemTopic topic, int diff, int grade) {
    switch (topic.id) {
      case 'rotation': return _genRotation(diff);
      case 'reflection': return _genReflection(diff);
      case 'cubes': return _genCubes(diff);
      case 'top_view': return _genTopView(diff);
      case 'paper_fold': return _genPaperFold(diff);
      case 'shadow': return _genShadow(diff);
      case 'matrix': return _genMatrix(diff);
      case 'pattern': return _genPattern(diff);
      case 'pattern_fill': return _genPatternFill(diff);
      case 'odd_one': return _genOddOne(diff);
      case 'analogy': return _genAnalogy(diff);
      case 'number_series': return _genNumberSeries(diff, grade);
      case 'cipher': return _genCipher(diff, grade);
      case 'scale': return _genScale(diff, grade);
      case 'part_whole': return _genPartWhole(diff);
      case 'memory': return _genMemory(diff);
      case 'attention': return _genAttention(diff);
      case 'verbal':
      default: return _genVerbal(diff);
    }
  }

  QuizQuestion _genRotation(int diff) {
    final shapeId = _rng.nextInt(4);
    final startRot = _rng.nextInt(4);
    final steps = diff == 1 ? 1 : (diff == 2 ? 2 : 3);
    final clockwise = diff < 3 || _rng.nextBool();
    final targetRot = clockwise ? (startRot + steps) % 4 : (startRot - steps + 400) % 4;
    final color = palette[_rng.nextInt(palette.length)];
    final dirText = clockwise ? 'saat yönünde' : 'saat yönünün tersine';
    return _shuffleOptions(
      topicId: 'rotation', group: MainGroup.visual,
      prompt: 'Şekli $dirText ${steps * 90}° döndürürsek hangisi oluşur?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: startRot, primaryColor: color),
      options: [
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: targetRot, primaryColor: color),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (targetRot + 1) % 4, primaryColor: color),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (targetRot + 3) % 4, primaryColor: color),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: targetRot, flipX: true, primaryColor: color),
      ],
      explanation: 'Kırmızı nokta $dirText ${steps * 90}° ilerler.',
    );
  }

  QuizQuestion _genReflection(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = palette[_rng.nextInt(palette.length)];
    return _shuffleOptions(
      topicId: 'reflection', group: MainGroup.visual,
      prompt: 'Bu şeklin sağdaki aynadaki yansıması hangisidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
      options: [
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, flipX: true, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 1) % 4, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 2) % 4, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 3) % 4, flipX: true, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
      ],
      explanation: 'Ayna yansımasında sağ ve sol yer değiştirir.',
    );
  }

  QuizQuestion _genCubes(int diff) {
    final maxH = diff == 1 ? 3 : (diff == 2 ? 4 : 5);
    final h0 = (diff == 1 ? 2 : 3) + _rng.nextInt(maxH - 1);
    final h1 = 1 + _rng.nextInt(h0);
    final h2 = 1 + _rng.nextInt(h0);
    final minFront = min(h1, h2);
    final h3 = diff == 3 ? _rng.nextInt(minFront) : (minFront > 1 ? 1 + _rng.nextInt(minFront - 1) : 0);
    final total = h0 + h1 + h2 + h3;
    final answers = <int>{total};
    while (answers.length < 4) { final c = total + _rng.nextInt(7) - 3; if (c > 0) answers.add(c); }
    final list = answers.toList()..remove(total)..insert(0, total);
    return _shuffleOptions(
      topicId: 'cubes', group: MainGroup.visual,
      prompt: 'Bu 3 boyutlu yapıda toplam kaç küp vardır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.cubeStack, data: [h0, h1, h2, h3]),
      options: list.map((n) => VisualSpec(type: VisualType.textBadge, text: '$n')).toList(),
      explanation: 'Arka:$h0 + Sol:$h1 + Sağ:$h2 + Ön:$h3 = $total küp.',
    );
  }

  QuizQuestion _genTopView(int diff) {
    final h0 = 2 + _rng.nextInt(3);
    final h1 = 1 + _rng.nextInt(h0);
    final h2 = 1 + _rng.nextInt(h0);
    final h3 = _rng.nextInt(min(h1, h2));
    return _shuffleOptions(
      topicId: 'top_view', group: MainGroup.visual,
      prompt: 'Bu küp yapısının ÜSTTEN görünüşü (yükseklik sayıları) hangisidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.cubeStack, data: [h0, h1, h2, h3]),
      options: [
        VisualSpec(type: VisualType.topViewGrid, data: [h0, h2, h1, h3]),
        VisualSpec(type: VisualType.topViewGrid, data: [h1, h0, h3, h2]),
        VisualSpec(type: VisualType.topViewGrid, data: [h2, h3, h0, h1]),
        VisualSpec(type: VisualType.topViewGrid, data: [h0, h1, h2, max(0, h3 - 1)]),
      ],
      explanation: 'Arka sütun üstte, ön sütun altta görünür.',
    );
  }

  QuizQuestion _genPaperFold(int diff) {
    final hole = _rng.nextInt(4);
    final opened = [0, 1, 2, 3];
    return _shuffleOptions(
      topicId: 'paper_fold', group: MainGroup.visual,
      prompt: 'Dörde katlanıp delinen kağıt tamamen açıldığında hangisi oluşur?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.paperFold, data: [hole]),
      options: [
        VisualSpec(type: VisualType.paperFold, data: opened),
        VisualSpec(type: VisualType.paperFold, data: [0, 1]),
        VisualSpec(type: VisualType.paperFold, data: [0, 2]),
        VisualSpec(type: VisualType.paperFold, data: [1, 2, 3]),
      ],
      explanation: 'Dörde katlanmış kağıtta 1 delik açıldığında simetrik 4 delik oluşur.',
    );
  }

  QuizQuestion _genShadow(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = palette[_rng.nextInt(palette.length)];
    return _shuffleOptions(
      topicId: 'shadow', group: MainGroup.visual,
      prompt: 'Yukarıdaki şeklin tam gölgesi (silüeti) hangisidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, primaryColor: color),
      options: [
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, silhouette: true),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: (shapeId + 1) % 4, rotationQuarter: rot, silhouette: true),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 1) % 4, silhouette: true),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, flipX: true, silhouette: true),
      ],
      explanation: 'Gölgede hem dış şekil hem iç yuvarlak delik birebir aynı yöndedir.',
    );
  }

  QuizQuestion _genMatrix(int diff) {
    final shift = diff == 1 ? 0 : (diff == 2 ? 1 : 2);
    final grid = List.generate(9, (i) => ((i % 3) + (i ~/ 3) * shift) % 3);
    final ans = grid[8]; grid[8] = -1;
    return _shuffleOptions(
      topicId: 'matrix', group: MainGroup.logic,
      prompt: 'Matristeki soru işareti (?) yerine hangi şekil gelmelidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.matrixGrid, data: grid),
      options: [
        VisualSpec(type: VisualType.asymmetricShape, shapeId: ans, primaryColor: palette[ans]),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: (ans + 1) % 3, primaryColor: palette[(ans + 1) % 3]),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: (ans + 2) % 3, primaryColor: palette[(ans + 2) % 3]),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: 3, primaryColor: palette[3]),
      ],
      explanation: 'Satır ve sütunlardaki kayma kuralı takip edilir.',
    );
  }

  QuizQuestion _genPattern(int diff) {
    final cycleLen = diff == 1 ? 2 : (diff == 2 ? 3 : 4);
    final seq = List.generate(5, (i) => i % cycleLen);
    final nextVal = 5 % cycleLen;
    return _shuffleOptions(
      topicId: 'pattern', group: MainGroup.logic,
      prompt: 'Örüntüdeki sıradaki şekil hangisi olmalıdır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.patternRow, data: seq),
      options: List.generate(4, (i) => VisualSpec(type: VisualType.asymmetricShape, shapeId: (nextVal + i) % 4, primaryColor: palette[(nextVal + i) % 4])),
      explanation: 'Örüntü her $cycleLen adımda bir tekrar eder.',
    );
  }

  QuizQuestion _genPatternFill(int diff) {
    final grid = [0, 1, 0, 1, 2, 1, 0, 1, -1];
    return _shuffleOptions(
      topicId: 'pattern_fill', group: MainGroup.logic,
      prompt: 'Simetrik desendeki eksik (?) kare hangi renk olmalıdır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.patternGrid, data: grid),
      options: [
        VisualSpec(type: VisualType.textBadge, text: 'Mavi'),
        VisualSpec(type: VisualType.textBadge, text: 'Yeşil'),
        VisualSpec(type: VisualType.textBadge, text: 'Turuncu'),
        VisualSpec(type: VisualType.textBadge, text: 'Mor'),
      ],
      explanation: 'Desen köşelerden merkeze doğru simetriktir; eksik köşe Mavi olur.',
    );
  }

  QuizQuestion _genOddOne(int diff) {
    final s = _rng.nextInt(4);
    final c = palette[_rng.nextInt(palette.length)];
    return _shuffleOptions(
      topicId: 'odd_one', group: MainGroup.logic,
      prompt: '3 şekil aynı şeklin döndürülmüş halidir. FARKLI olanı bul!',
      difficulty: diff, qVis: null,
      options: [
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s, rotationQuarter: 0, flipX: true, primaryColor: c),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s, rotationQuarter: 0, primaryColor: c),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s, rotationQuarter: 1, primaryColor: c),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s, rotationQuarter: 2, primaryColor: c),
      ],
      explanation: 'Doğru cevap ayna yansımasıyla ters çevrilmiştir.',
    );
  }

  QuizQuestion _genAnalogy(int diff) {
    final s1 = _rng.nextInt(4); final s2 = (s1 + 1) % 4;
    final rotA = _rng.nextInt(4); final rotStep = diff == 1 ? 1 : (diff == 2 ? 2 : 3);
    final rotB = _rng.nextInt(4); final targetRotB = (rotB + rotStep) % 4;
    return _shuffleOptions(
      topicId: 'analogy', group: MainGroup.logic,
      prompt: 'Soldaki dönüşüm kuralını sağdaki şekle uygula:',
      difficulty: diff, qVis: VisualSpec(type: VisualType.analogyPair, data: [s1, rotA, rotStep, s2, rotB]),
      options: [
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: targetRotB, primaryColor: palette[2]),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: rotB, primaryColor: palette[0]),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: (targetRotB + 1) % 4, primaryColor: palette[2]),
        VisualSpec(type: VisualType.asymmetricShape, shapeId: s1, rotationQuarter: targetRotB, primaryColor: palette[2]),
      ],
      explanation: 'Soldaki kural (${rotStep * 90}° dönüş + turuncu) sağdaki şekle uygulanır.',
    );
  }

  QuizQuestion _genNumberSeries(int diff, int grade) {
    final start = 2 + _rng.nextInt(5 * grade);
    final step = diff == 1 ? 2 : (3 + _rng.nextInt(3 + grade));
    final seq = diff == 3 ? [start, start + 3, start + 8, start + 15] : List.generate(4, (i) => start + i * step);
    final ans = diff == 3 ? start + 24 : start + 4 * step;
    return _shuffleOptions(
      topicId: 'number_series', group: MainGroup.numeric,
      prompt: 'Sayı dizisindeki ? yerine hangi sayı gelmelidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.textBadge, text: '${seq.join(' - ')} - ?'),
      options: [ans, ans + 2, max(1, ans - 1), ans + step].map((n) => VisualSpec(type: VisualType.textBadge, text: '$n')).toList(),
      explanation: diff == 3 ? 'Farklar +3, +5, +7, +9 şeklinde artar.' : 'Her adımda +$step artar.',
    );
  }

  QuizQuestion _genCipher(int diff, int grade) {
    final a = 2 + _rng.nextInt(3 + grade); final b = 3 + _rng.nextInt(4 + grade);
    final ans = diff == 1 ? a + b : a * 2 + b;
    return _shuffleOptions(
      topicId: 'cipher', group: MainGroup.numeric,
      prompt: 'Sembollerin değerlerine göre işlemin sonucu kaçtır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.textBadge, text: '★ = $a | ▲ = $b\n${diff == 1 ? '★ + ▲' : '2×★ + ▲'} = ?'),
      options: [ans, ans + 2, max(1, ans - 1), ans + 4].map((n) => VisualSpec(type: VisualType.textBadge, text: '$n')).toList(),
      explanation: 'Sayıları yerine koyduğumuzda sonuç $ans olur.',
    );
  }

  QuizQuestion _genScale(int diff, int grade) {
    final elma = 2 + _rng.nextInt(2 + grade); final armut = elma * 2;
    final count = diff == 1 ? 1 : (diff == 2 ? 2 : 3); final ans = armut * count;
    return _shuffleOptions(
      topicId: 'scale', group: MainGroup.numeric,
      prompt: 'Terazi dengede olduğuna göre ? kaç kg olmalıdır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.textBadge, text: '🍎=$elma kg | 🍐=🍎+🍎\n$count adet 🍐 = ? kg'),
      options: [ans, ans + elma, max(1, ans - elma), ans + 3].map((n) => VisualSpec(type: VisualType.textBadge, text: '$n kg')).toList(),
      explanation: '1 armut $armut kg eder. Toplam $ans kg.',
    );
  }

  QuizQuestion _genPartWhole(int diff) {
    // Zorlaştırıldı: 6 veya 8 dilimli daire!
    final slices = diff == 1 ? 4 : (diff == 2 ? 6 : 8);
    final missing = _rng.nextInt(slices);
    final color = palette[_rng.nextInt(palette.length)];
    return _shuffleOptions(
      topicId: 'part_whole', group: MainGroup.numeric,
      prompt: '$slices dilimli daireyi tamamlamak için hangi eksik parça gerekir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.pieSlices, data: [slices, missing, 1], primaryColor: color),
      options: List.generate(4, (i) => VisualSpec(type: VisualType.pieSlices, data: [slices, (missing + i) % slices, 0], primaryColor: color)),
      explanation: 'Eksik dilimin açısı ve konumu boşlukla birebir örtüşmelidir.',
    );
  }

  QuizQuestion _genMemory(int diff) {
    // Çeşitlendirildi: 3x3 veya 4x4 grid + farklı renkler!
    final gridSize = diff >= 2 ? 4 : 3;
    final maxCells = gridSize * gridSize;
    final count = diff == 1 ? 3 : (diff == 2 ? 5 : 6);
    final color = palette[_rng.nextInt(palette.length)];
    final active = <int>{};
    while (active.length < count) { active.add(_rng.nextInt(maxCells)); }
    final correctList = active.toList()..sort();
    List<int> mutate() {
      final s = Set<int>.from(active)..remove(active.first);
      for (int i = 0; i < maxCells; i++) { if (!active.contains(i)) { s.add(i); break; } }
      return s.toList()..sort();
    }
    return _shuffleOptions(
      topicId: 'memory', group: MainGroup.verbalMemory,
      prompt: 'Renkli karelerin yerini aklında tut! Hangisi doğru tablodur?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.memoryGrid, data: [gridSize, ...correctList], primaryColor: color),
      options: [
        VisualSpec(type: VisualType.memoryGrid, data: [gridSize, ...correctList], primaryColor: color),
        VisualSpec(type: VisualType.memoryGrid, data: [gridSize, ...mutate()], primaryColor: color),
        VisualSpec(type: VisualType.memoryGrid, data: [gridSize, ...correctList.map((e) => (e + 1) % maxCells)], primaryColor: color),
        VisualSpec(type: VisualType.memoryGrid, data: [gridSize, ...correctList.map((e) => (e + 2) % maxCells)], primaryColor: color),
      ],
      explanation: '3 saniye gösterilen renkli karelerin konumu doğru seçenekteki gibidir.',
      isMemory: true,
    );
  }

  QuizQuestion _genAttention(int diff) {
    final s = _rng.nextInt(4); final r = _rng.nextInt(4); final c = palette[_rng.nextInt(palette.length)];
    final q = VisualSpec(type: VisualType.asymmetricShape, shapeId: s, rotationQuarter: r, primaryColor: c, accentColor: const Color(0xFF10B981));
    return _shuffleOptions(
      topicId: 'attention', group: MainGroup.verbalMemory,
      prompt: 'Yukarıdaki şeklin BİREBİR AYNISINI bul!',
      difficulty: diff, qVis: q,
      options: [q, VisualSpec(type: VisualType.asymmetricShape, shapeId: s, rotationQuarter: r, flipX: true, primaryColor: c, accentColor: const Color(0xFF10B981)), VisualSpec(type: VisualType.asymmetricShape, shapeId: s, rotationQuarter: (r + 1) % 4, primaryColor: c, accentColor: const Color(0xFF10B981)), VisualSpec(type: VisualType.asymmetricShape, shapeId: (s + 1) % 4, rotationQuarter: r, primaryColor: c, accentColor: const Color(0xFF10B981))],
      explanation: 'Şeklin yönü ve yeşil noktası birebir aynı olmalıdır.',
    );
  }

  QuizQuestion _genVerbal(int diff) {
    final bank = [
      ('Kuş : Yuva  ise  Arı : ?', ['Kovan', 'Deniz', 'Orman', 'Kafes'], 'Kuş yuvada, arı kovanda yaşar.'),
      ('Doktor : Hastane  ise  Öğretmen : ?', ['Okul', 'Market', 'Park', 'Fırın'], 'Doktor hastanede, öğretmen okulda çalışır.'),
      ('Gündüz : Güneş  ise  Gece : ?', ['Ay', 'Bulut', 'Yağmur', 'Rüzgar'], 'Gündüz güneş, gece ay görünür.'),
      ('Kalem : Yazmak  ise  Makas : ?', ['Kesmek', 'Çizmek', 'Boyamak', 'Silmek'], 'Kalem yazmaya, makas kesmeye yarar.'),
      ('Kış : Kar  ise  Yaz : ?', ['Sıcak', 'Buz', 'Yaprak', 'Sis'], 'Kış karla, yaz sıcakla ilişkilidir.'),
    ];
    final item = bank[_rng.nextInt(bank.length)];
    return _shuffleOptions(
      topicId: 'verbal', group: MainGroup.verbalMemory,
      prompt: 'Kelimeler arasındaki ilişkiyi bul ve boşluğu tamamla:',
      difficulty: diff, qVis: VisualSpec(type: VisualType.textBadge, text: item.$1),
      options: item.$2.map((t) => VisualSpec(type: VisualType.textBadge, text: t)).toList(),
      explanation: item.$3,
    );
  }

  QuizQuestion _shuffleOptions({required String topicId, required MainGroup group, required String prompt, required int difficulty, required VisualSpec? qVis, required List<VisualSpec> options, required String explanation, bool isMemory = false}) {
    final correct = options[0];
    final shuffled = List<VisualSpec>.from(options)..shuffle(_rng);
    return QuizQuestion(topicId: topicId, group: group, prompt: prompt, difficulty: difficulty, questionVisual: qVis, referenceVisual: null, options: shuffled, correctIndex: shuffled.indexOf(correct), explanation: explanation, isMemory: isMemory);
  }
}
