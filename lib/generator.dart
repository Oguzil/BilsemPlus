import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';

class QuestionGenerator {
  final Random _rng = Random();

  static const List<Color> palette = [
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFEA580C),
    Color(0xFF9333EA),
    Color(0xFFE11D48),
  ];

  int _pickRandomDifficulty(int level, int grade) {
    final effective = level + (grade - 1);
    final roll = _rng.nextInt(100);
    if (effective <= 2) {
      if (roll < 55) return 1;
      if (roll < 90) return 2;
      return 3;
    } else if (effective <= 5) {
      if (roll < 25) return 1;
      if (roll < 70) return 2;
      return 3;
    } else {
      if (roll < 15) return 1;
      if (roll < 50) return 2;
      return 3;
    }
  }

  List<QuizQuestion> generateSet({
    required int count,
    required int userLevel,
    required int grade,
    String? specificTopicId,
    MainGroup? specificGroup,
    List<String>? mistakeTopics,
  }) {
    final List<QuizQuestion> result = [];

    if (mistakeTopics != null && mistakeTopics.isNotEmpty) {
      for (final tid in mistakeTopics.take(count)) {
        final topic = kAllTopics.firstWhere((t) => t.id == tid, orElse: () => kAllTopics.first);
        final diff = _pickRandomDifficulty(userLevel, grade);
        result.add(_buildForTopic(topic, diff, grade));
      }
      result.shuffle(_rng);
      return result;
    }

    List<BilsemTopic> pool = kAllTopics;
    if (specificTopicId != null) {
      pool = kAllTopics.where((t) => t.id == specificTopicId).toList();
    } else if (specificGroup != null) {
      pool = kAllTopics.where((t) => t.group == specificGroup).toList();
    }

    for (int i = 0; i < count; i++) {
      final topic = pool[_rng.nextInt(pool.length)];
      final diff = _pickRandomDifficulty(userLevel, grade);
      result.add(_buildForTopic(topic, diff, grade));
    }
    result.shuffle(_rng);
    return result;
  }

  QuizQuestion _buildForTopic(BilsemTopic topic, int diff, int grade) {
    switch (topic.id) {
      case 'rotation': return _genRotation(diff);
      case 'reflection': return _genReflection(diff);
      case 'cubes': return _genCubes(diff);
      case 'shadow': return _genShadow(diff);
      case 'matrix': return _genMatrix(diff);
      case 'pattern': return _genPattern(diff);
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
    final degrees = steps * 90;
    final targetRot = (startRot + steps) % 4;
    final color = palette[_rng.nextInt(palette.length)];

    final qVis = VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: startRot, primaryColor: color);
    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: targetRot, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (targetRot + 1) % 4, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (targetRot + 2) % 4, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: targetRot, flipX: true, primaryColor: color),
    ];

    return _shuffleOptions(
      topicId: 'rotation', group: MainGroup.visual,
      prompt: 'Şekli saat yönünde $degrees° döndürürsek hangisi oluşur? (Kırmızı noktayı takip et!)',
      difficulty: diff, qVis: qVis, options: options,
      explanation: 'Kırmızı yön noktası saat yönünde $steps çeyrek tur ($degrees°) ilerler.',
    );
  }

  QuizQuestion _genReflection(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = palette[_rng.nextInt(palette.length)];

    final qVis = VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, primaryColor: color, accentColor: const Color(0xFFF59E0B));
    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, flipX: true, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 1) % 4, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 2) % 4, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 3) % 4, flipX: true, primaryColor: color, accentColor: const Color(0xFFF59E0B)),
    ];

    return _shuffleOptions(
      topicId: 'reflection', group: MainGroup.visual,
      prompt: 'Bu şeklin sağdaki aynadaki yansıması hangisidir?',
      difficulty: diff, qVis: qVis, options: options,
      explanation: 'Ayna yansımasında şeklin sağ ve sol tarafları yer değiştirir.',
    );
  }

  QuizQuestion _genCubes(int diff) {
    final maxH = diff == 1 ? 2 : (diff == 2 ? 3 : 4);
    final h0 = 1 + _rng.nextInt(maxH);
    final h1 = 1 + _rng.nextInt(maxH);
    final h2 = 1 + _rng.nextInt(maxH);
    final h3 = _rng.nextInt(maxH);
    final total = h0 + h1 + h2 + h3;

    final answers = <int>{total};
    while (answers.length < 4) {
      final c = total + _rng.nextInt(5) - 2;
      if (c > 0) answers.add(c);
    }
    final list = answers.toList()..remove(total)..insert(0, total);

    return _shuffleOptions(
      topicId: 'cubes', group: MainGroup.visual,
      prompt: 'Bu 3 boyutlu yapıda görünmeyenler dahil toplam kaç küp vardır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.cubeStack, data: [h0, h1, h2, h3]),
      options: list.map((n) => VisualSpec(type: VisualType.textBadge, text: '$n')).toList(),
      explanation: 'Sütunlardaki küp sayıları toplamı: $h0 + $h1 + $h2 + $h3 = $total küp.',
    );
  }

  QuizQuestion _genShadow(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = palette[_rng.nextInt(palette.length)];

    final qVis = VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, primaryColor: color);
    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, silhouette: true),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (shapeId + 1) % 4, rotationQuarter: rot, silhouette: true),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 1) % 4, silhouette: true),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, flipX: true, silhouette: true),
    ];

    return _shuffleOptions(
      topicId: 'shadow', group: MainGroup.visual,
      prompt: 'Yukarıdaki şeklin tam gölgesi (silüeti) hangisidir?',
      difficulty: diff, qVis: qVis, options: options,
      explanation: 'Gölge, şeklin yönü ve kenar hatlarıyla birebir aynı olmalıdır.',
    );
  }

  QuizQuestion _genMatrix(int diff) {
    final shift = diff == 1 ? 0 : 1;
    final grid = <int>[];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        grid.add((c + r * shift) % 3);
      }
    }
    final correctShape = grid[8];
    grid[8] = -1;

    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: correctShape, primaryColor: palette[correctShape]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (correctShape + 1) % 3, primaryColor: palette[(correctShape + 1) % 3]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (correctShape + 2) % 3, primaryColor: palette[(correctShape + 2) % 3]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: 3, primaryColor: palette[3]),
    ];

    return _shuffleOptions(
      topicId: 'matrix', group: MainGroup.logic,
      prompt: 'Matristeki soru işareti (?) yerine hangi şekil gelmelidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.matrixGrid, data: grid), options: options,
      explanation: 'Her satırdaki şekil sırası belirli bir kurala göre tekrar eder.',
    );
  }

  QuizQuestion _genPattern(int diff) {
    final cycleLen = diff == 1 ? 2 : 3;
    final seq = List.generate(5, (i) => i % cycleLen);
    final nextVal = 5 % cycleLen;

    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: nextVal, primaryColor: palette[nextVal]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (nextVal + 1) % 4, primaryColor: palette[(nextVal + 1) % 4]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (nextVal + 2) % 4, primaryColor: palette[(nextVal + 2) % 4]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (nextVal + 3) % 4, primaryColor: palette[(nextVal + 3) % 4]),
    ];

    return _shuffleOptions(
      topicId: 'pattern', group: MainGroup.logic,
      prompt: 'Örüntüdeki sıradaki şekil hangisi olmalıdır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.patternRow, data: seq), options: options,
      explanation: 'Örüntü her $cycleLen adımda bir kendini tekrar ediyor.',
    );
  }

  QuizQuestion _genOddOne(int diff) {
    final baseShape = _rng.nextInt(4);
    final color = palette[_rng.nextInt(palette.length)];

    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 0, flipX: true, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 0, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 1, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 2, primaryColor: color),
    ];

    return _shuffleOptions(
      topicId: 'odd_one', group: MainGroup.logic,
      prompt: '3 şekil aynı şeklin döndürülmüş halidir. FARKLI olanı bul!',
      difficulty: diff, qVis: null, options: options,
      explanation: 'Diğer 3 şekil sadece döndürülmüştür; doğru cevap ters çevrilmiştir (ayna yansıması).',
    );
  }

  QuizQuestion _genAnalogy(int diff) {
    final s1 = _rng.nextInt(4);
    final s2 = (s1 + 1) % 4;
    final startRot = _rng.nextInt(4);
    final targetRot = (startRot + 1) % 4;
    final c1 = palette[0];
    final c2 = palette[2];

    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: targetRot, primaryColor: c2),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: startRot, primaryColor: c1),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: (targetRot + 1) % 4, primaryColor: c2),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s1, rotationQuarter: targetRot, primaryColor: c2),
    ];

    return _shuffleOptions(
      topicId: 'analogy', group: MainGroup.logic,
      prompt: 'Başlangıç şekline uygulanan kuralı (90° saat yönü + turuncu) yeni şekle uygula:',
      difficulty: diff,
      qVis: VisualSpec(
        type: VisualType.textBadge,
        text: 'Başlangıç: Şekil ${s1 + 1} (${startRot * 90}°)  →  90° + Turuncu',
      ),
      options: options,
      explanation: 'Başlangıçtaki kural 90° saat yönünde dönme ve turuncu renge geçiş olduğu için doğru cevap budur.',
    );
  }

  QuizQuestion _genNumberSeries(int diff, int grade) {
    final start = 2 + _rng.nextInt(5 * grade);
    final step = diff == 1 ? (2 + _rng.nextInt(3)) : (3 + _rng.nextInt(4 + grade));
    List<int> seq;
    int answer;
    String exp;

    if (diff == 3) {
      seq = [start];
      int d = 2;
      for (int i = 0; i < 4; i++) {
        seq.add(seq.last + d);
        d++;
      }
      answer = seq.last + d;
      exp = 'Sayılar arasındaki fark her adımda 1 artıyor (+2, +3, +4, +5, +6).';
    } else {
      seq = List.generate(4, (i) => start + i * step);
      answer = start + 4 * step;
      exp = 'Sayılar her adımda +$step artıyor.';
    }

    final opts = [answer, answer + 2, max(1, answer - 1), answer + step]
        .map((n) => VisualSpec(type: VisualType.textBadge, text: '$n'))
        .toList();

    return _shuffleOptions(
      topicId: 'number_series', group: MainGroup.numeric,
      prompt: 'Sayı dizisindeki soru işareti (?) yerine hangi sayı gelmelidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.textBadge, text: '${seq.join('  -  ')}  -  ?'),
      options: opts, explanation: exp,
    );
  }

  QuizQuestion _genCipher(int diff, int grade) {
    final a = 2 + _rng.nextInt(3 + grade);
    final b = 3 + _rng.nextInt(4 + grade);
    final ans = diff == 1 ? (a + b) : (a * 2 + b);
    final expr = diff == 1 ? '★ + ▲ = ?' : '★ + ★ + ▲ = ?';

    final opts = [ans, ans + 1, ans + 2, max(1, ans - 2)]
        .map((n) => VisualSpec(type: VisualType.textBadge, text: '$n'))
        .toList();

    return _shuffleOptions(
      topicId: 'cipher', group: MainGroup.numeric,
      prompt: 'Sembollerin değerlerine göre işlemin sonucu kaçtır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.textBadge, text: '★ = $a   |   ▲ = $b\n$expr'),
      options: opts, explanation: 'Sembollerin yerine sayılarını koyduğumuzda sonuç $ans olur.',
    );
  }

  QuizQuestion _genScale(int diff, int grade) {
    final elma = 2 + _rng.nextInt(2 + grade);
    final armut = elma * 2;
    final targetCount = diff == 1 ? 1 : (diff == 2 ? 2 : 3);
    final ans = armut * targetCount;

    final opts = [ans, ans + elma, max(1, ans - elma), ans + 3]
        .map((n) => VisualSpec(type: VisualType.textBadge, text: '$n kg'))
        .toList();

    return _shuffleOptions(
      topicId: 'scale', group: MainGroup.numeric,
      prompt: 'Terazi dengede olduğuna göre soru işareti kaç kg olmalıdır?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.textBadge, text: '🍎 = $elma kg\n🍐 = 🍎 + 🍎\n$targetCount adet 🍐 = ? kg'),
      options: opts, explanation: '1 armut = $armut kg. $targetCount adet armut = $ans kg eder.',
    );
  }

  QuizQuestion _genPartWhole(int diff) {
    final missingSlice = _rng.nextInt(4);
    final color = palette[_rng.nextInt(palette.length)];

    final options = List.generate(4, (i) {
      return VisualSpec(type: VisualType.pieSlices, data: [(missingSlice + i) % 4, 0], primaryColor: color);
    });

    return _shuffleOptions(
      topicId: 'part_whole', group: MainGroup.numeric,
      prompt: 'Daireyi tam bir bütün yapmak için hangi eksik parça yerleştirilmelidir?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.pieSlices, data: [missingSlice, 1], primaryColor: color),
      options: options, explanation: 'Eksik olan çeyrek dilimin yönü dairedeki boşlukla birebir örtüşmelidir.',
    );
  }

  QuizQuestion _genMemory(int diff) {
    final count = diff == 1 ? 3 : (diff == 2 ? 4 : 5);
    final active = <int>{};
    while (active.length < count) {
      active.add(_rng.nextInt(9));
    }
    final correctList = active.toList()..sort();

    List<int> mutate() {
      final s = Set<int>.from(active)..remove(active.first);
      for (int i = 0; i < 9; i++) {
        if (!active.contains(i)) { s.add(i); break; }
      }
      return s.toList()..sort();
    }

    final options = <VisualSpec>[
      VisualSpec(type: VisualType.memoryGrid, data: correctList),
      VisualSpec(type: VisualType.memoryGrid, data: mutate()),
      VisualSpec(type: VisualType.memoryGrid, data: correctList.map((e) => (e + 1) % 9).toList()),
      VisualSpec(type: VisualType.memoryGrid, data: correctList.map((e) => (e + 2) % 9).toList()),
    ];

    return _shuffleOptions(
      topicId: 'memory', group: MainGroup.verbalMemory,
      prompt: 'Renkli karelerin yerini aklında tut! Hangisi az önce gördüğün tabloydu?',
      difficulty: diff, qVis: VisualSpec(type: VisualType.memoryGrid, data: correctList),
      options: options, explanation: '3 saniye boyunca gösterilen renkli karelerin konumu doğru seçenekteki gibidir.',
      isMemory: true,
    );
  }

  QuizQuestion _genAttention(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = palette[_rng.nextInt(palette.length)];

    final qVis = VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, primaryColor: color, accentColor: const Color(0xFF10B981));
    final options = <VisualSpec>[
      qVis,
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, flipX: true, primaryColor: color, accentColor: const Color(0xFF10B981)),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 1) % 4, primaryColor: color, accentColor: const Color(0xFF10B981)),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (shapeId + 1) % 4, rotationQuarter: rot, primaryColor: color, accentColor: const Color(0xFF10B981)),
    ];

    return _shuffleOptions(
      topicId: 'attention', group: MainGroup.verbalMemory,
      prompt: 'Yukarıdaki şeklin BİREBİR AYNISINI dikkatlice bul!',
      difficulty: diff, qVis: qVis, options: options,
      explanation: 'Dikkat sorularında şeklin hem yönü hem de yeşil işaret noktası birebir aynı olmalıdır.',
    );
  }

  QuizQuestion _genVerbal(int diff) {
    final bank = [
      ('Kuş : Yuva  ise  Arı : ?', ['Kovan', 'Deniz', 'Orman', 'Kafes'], 'Kuş yuvada, arı ise kovanda yaşar.'),
      ('Doktor : Hastane  ise  Öğretmen : ?', ['Okul', 'Market', 'Park', 'Fırın'], 'Doktor hastanede, öğretmen okulda çalışır.'),
      ('Gündüz : Güneş  ise  Gece : ?', ['Ay', 'Bulut', 'Yağmur', 'Rüzgar'], 'Gündüz güneş, gece ise ay görünür.'),
      ('Kalem : Yazmak  ise  Makas : ?', ['Kesmek', 'Çizmek', 'Boyamak', 'Silmek'], 'Kalem yazmaya, makas kesmeye yarar.'),
      ('Kış : Kar  ise  Yaz : ?', ['Sıcak', 'Buz', 'Yaprak', 'Sis'], 'Kış karla, yaz ise sıcakla ilişkilidir.'),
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

  QuizQuestion _shuffleOptions({
    required String topicId,
    required MainGroup group,
    required String prompt,
    required int difficulty,
    required VisualSpec? qVis,
    required List<VisualSpec> options,
    required String explanation,
    bool isMemory = false,
  }) {
    final correct = options[0];
    final shuffled = List<VisualSpec>.from(options)..shuffle(_rng);
    return QuizQuestion(
      topicId: topicId, group: group, prompt: prompt, difficulty: difficulty,
      questionVisual: qVis, options: shuffled, correctIndex: shuffled.indexOf(correct),
      explanation: explanation, isMemory: isMemory,
    );
  }
}
