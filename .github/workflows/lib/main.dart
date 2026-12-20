import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BilsemPlusApp());
}

class BilsemPlusApp extends StatelessWidget {
  const BilsemPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bilsem Plus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8FC),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Color(0xFFF6F8FC),
          foregroundColor: Color(0xFF1E293B),
        ),
      ),
      home: const MainShell(),
    );
  }
}

// ============================================================================
// VERI MODELLERI & 15 ALAN (4 ANA GRUP)
// ============================================================================

enum MainGroup { visual, logic, numeric, verbalMemory }

class BilsemTopic {
  final String id;
  final String title;
  final String subtitle;
  final MainGroup group;
  final IconData icon;
  final Color color;

  const BilsemTopic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.group,
    required this.icon,
    required this.color,
  });
}

const List<BilsemTopic> kAllTopics = [
  // 1. GORSEL & UZAMSAL ZEKA (4 Alan)
  BilsemTopic(
    id: 'rotation',
    title: 'Döndürme',
    subtitle: '90°, 180°, 270° yön bulma',
    group: MainGroup.visual,
    icon: Icons.rotate_right_rounded,
    color: Color(0xFF2563EB),
  ),
  BilsemTopic(
    id: 'reflection',
    title: 'Ayna Yansıması',
    subtitle: 'Yatay ve dikey simetri',
    group: MainGroup.visual,
    icon: Icons.flip_rounded,
    color: Color(0xFF0284C7),
  ),
  BilsemTopic(
    id: 'cubes',
    title: '3D Küp Sayma',
    subtitle: 'Gizli küpleri hesapla',
    group: MainGroup.visual,
    icon: Icons.view_in_ar_rounded,
    color: Color(0xFF0D9488),
  ),
  BilsemTopic(
    id: 'shadow',
    title: 'Gölge & Silüet',
    subtitle: 'Doğru gölgeyi eşleştir',
    group: MainGroup.visual,
    icon: Icons.contrast_rounded,
    color: Color(0xFF4F46E5),
  ),

  // 2. MANTIK & MATRIS (4 Alan)
  BilsemTopic(
    id: 'matrix',
    title: 'Matris Tamamlama',
    subtitle: 'Eksik kareyi bul',
    group: MainGroup.logic,
    icon: Icons.grid_view_rounded,
    color: Color(0xFF7C3AED),
  ),
  BilsemTopic(
    id: 'pattern',
    title: 'Şekil Örüntüsü',
    subtitle: 'Sıradaki şekli tahmin et',
    group: MainGroup.logic,
    icon: Icons.linear_scale_rounded,
    color: Color(0xFF9333EA),
  ),
  BilsemTopic(
    id: 'odd_one',
    title: 'Farklı Olanı Bul',
    subtitle: 'Kuralı bozan şekil',
    group: MainGroup.logic,
    icon: Icons.rule_rounded,
    color: Color(0xFFC026D3),
  ),
  BilsemTopic(
    id: 'analogy',
    title: 'Şekil Analojisi',
    subtitle: 'İlişkiyi diğerine uygula',
    group: MainGroup.logic,
    icon: Icons.compare_arrows_rounded,
    color: Color(0xFFDB2777),
  ),

  // 3. SAYISAL & SIFRELEME (4 Alan)
  BilsemTopic(
    id: 'number_series',
    title: 'Sayı Dizileri',
    subtitle: 'Artış kuralını çöz',
    group: MainGroup.numeric,
    icon: Icons.looks_one_rounded,
    color: Color(0xFFEA580C),
  ),
  BilsemTopic(
    id: 'cipher',
    title: 'Şifreleme',
    subtitle: 'Sembol-sayı eşleştirme',
    group: MainGroup.numeric,
    icon: Icons.vpn_key_rounded,
    color: Color(0xFFD97706),
  ),
  BilsemTopic(
    id: 'scale',
    title: 'Terazi & Denge',
    subtitle: 'Ağırlık mantığı kur',
    group: MainGroup.numeric,
    icon: Icons.balance_rounded,
    color: Color(0xFFCA8A04),
  ),
  BilsemTopic(
    id: 'part_whole',
    title: 'Parça - Bütün',
    subtitle: 'Eksik dilimi tamamla',
    group: MainGroup.numeric,
    icon: Icons.pie_chart_rounded,
    color: Color(0xFFE11D48),
  ),

  // 4. SOZEL, DIKKAT & HAFIZA (3 Alan)
  BilsemTopic(
    id: 'memory',
    title: 'Kısa Süreli Hafıza',
    subtitle: '3 saniye bak ve hatırla',
    group: MainGroup.verbalMemory,
    icon: Icons.psychology_rounded,
    color: Color(0xFF16A34A),
  ),
  BilsemTopic(
    id: 'attention',
    title: 'Dikkat & Odaklanma',
    subtitle: 'Aynısını hızla yakala',
    group: MainGroup.verbalMemory,
    icon: Icons.center_focus_strong_rounded,
    color: Color(0xFF059669),
  ),
  BilsemTopic(
    id: 'verbal',
    title: 'Sözel Mantık',
    subtitle: 'Kelime ilişkisi ve sıralama',
    group: MainGroup.verbalMemory,
    icon: Icons.menu_book_rounded,
    color: Color(0xFF0891B2),
  ),
];

String groupTitle(MainGroup g) {
  switch (g) {
    case MainGroup.visual:
      return 'Görsel & Uzamsal';
    case MainGroup.logic:
      return 'Mantık & Matris';
    case MainGroup.numeric:
      return 'Sayısal & Şifreleme';
    case MainGroup.verbalMemory:
      return 'Sözel, Dikkat & Hafıza';
  }
}

IconData groupIcon(MainGroup g) {
  switch (g) {
    case MainGroup.visual:
      return Icons.visibility_rounded;
    case MainGroup.logic:
      return Icons.extension_rounded;
    case MainGroup.numeric:
      return Icons.calculate_rounded;
    case MainGroup.verbalMemory:
      return Icons.lightbulb_rounded;
  }
}

Color groupColor(MainGroup g) {
  switch (g) {
    case MainGroup.visual:
      return const Color(0xFF2563EB);
    case MainGroup.logic:
      return const Color(0xFF7C3AED);
    case MainGroup.numeric:
      return const Color(0xFFEA580C);
    case MainGroup.verbalMemory:
      return const Color(0xFF16A34A);
  }
}

// ============================================================================
// KULLANICI ISTATISTIK & LEVEL YONETICISI
// ============================================================================

class ProgressManager extends ChangeNotifier {
  int xp = 0;
  int totalSolved = 0;
  int totalCorrect = 0;
  int dailyMissionSolved = 0;
  bool dailyExamDone = false;
  int streak = 1;
  String lastDate = '';
  Map<String, int> groupSolved = {};
  Map<String, int> groupCorrect = {};

  int get level => (xp ~/ 100) + 1;
  int get xpInCurrentLevel => xp % 100;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    xp = prefs.getInt('xp') ?? 0;
    totalSolved = prefs.getInt('totalSolved') ?? 0;
    totalCorrect = prefs.getInt('totalCorrect') ?? 0;
    dailyMissionSolved = prefs.getInt('dailyMissionSolved') ?? 0;
    dailyExamDone = prefs.getBool('dailyExamDone') ?? false;
    streak = prefs.getInt('streak') ?? 1;
    lastDate = prefs.getString('lastDate') ?? '';

    final today = _todayKey();
    if (lastDate != today) {
      dailyMissionSolved = 0;
      dailyExamDone = false;
      if (lastDate.isNotEmpty) {
        streak += 1;
      }
      lastDate = today;
      await _save();
    }

    for (final g in MainGroup.values) {
      groupSolved[g.name] = prefs.getInt('gs_${g.name}') ?? 0;
      groupCorrect[g.name] = prefs.getInt('gc_${g.name}') ?? 0;
    }
    notifyListeners();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> recordAnswer({
    required MainGroup group,
    required bool isCorrect,
    required bool isDailyMission,
  }) async {
    totalSolved += 1;
    groupSolved[group.name] = (groupSolved[group.name] ?? 0) + 1;

    if (isCorrect) {
      totalCorrect += 1;
      xp += 15;
      groupCorrect[group.name] = (groupCorrect[group.name] ?? 0) + 1;
    } else {
      xp += 3;
    }

    if (isDailyMission && dailyMissionSolved < 20) {
      dailyMissionSolved += 1;
    }

    await _save();
    notifyListeners();
  }

  Future<void> markDailyExamDone() async {
    dailyExamDone = true;
    xp += 40;
    await _save();
    notifyListeners();
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    xp = 0;
    totalSolved = 0;
    totalCorrect = 0;
    dailyMissionSolved = 0;
    dailyExamDone = false;
    streak = 1;
    lastDate = _todayKey();
    groupSolved.clear();
    groupCorrect.clear();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('xp', xp);
    await prefs.setInt('totalSolved', totalSolved);
    await prefs.setInt('totalCorrect', totalCorrect);
    await prefs.setInt('dailyMissionSolved', dailyMissionSolved);
    await prefs.setBool('dailyExamDone', dailyExamDone);
    await prefs.setInt('streak', streak);
    await prefs.setString('lastDate', lastDate);
    for (final g in MainGroup.values) {
      await prefs.setInt('gs_${g.name}', groupSolved[g.name] ?? 0);
      await prefs.setInt('gc_${g.name}', groupCorrect[g.name] ?? 0);
    }
  }
}

// ============================================================================
// SORU MODELI & GORSEL VERI YAPILARI
// ============================================================================

enum VisualType {
  asymmetricShape,
  matrixGrid,
  patternRow,
  cubeStack,
  pieSlices,
  textBadge,
  memoryGrid,
}

class VisualSpec {
  final VisualType type;
  final int shapeId;
  final int rotationQuarter; // 0, 1, 2, 3 (90 derece katlari)
  final bool flipX;
  final bool silhouette;
  final Color primaryColor;
  final Color accentColor;
  final List<int> data;
  final String text;

  const VisualSpec({
    required this.type,
    this.shapeId = 0,
    this.rotationQuarter = 0,
    this.flipX = false,
    this.silhouette = false,
    this.primaryColor = const Color(0xFF2563EB),
    this.accentColor = const Color(0xFFEF4444),
    this.data = const [],
    this.text = '',
  });
}

class QuizQuestion {
  final String topicId;
  final MainGroup group;
  final String prompt;
  final int difficulty; // 1, 2, 3
  final VisualSpec? questionVisual;
  final List<VisualSpec> options;
  final int correctIndex;
  final String explanation;
  final bool isMemory;

  const QuizQuestion({
    required this.topicId,
    required this.group,
    required this.prompt,
    required this.difficulty,
    this.questionVisual,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.isMemory = false,
  });
}

// ============================================================================
// AKILLI SORU URETICI (LEVEL BAZLI + RANDOM ZORLUK)
// ============================================================================

class QuestionGenerator {
  final Random _rng = Random();

  static const List<Color> _palette = [
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFEA580C),
    Color(0xFF9333EA),
    Color(0xFFE11D48),
  ];

  /// Level arttikca zor sorularin gelme olasiligi artar ama sira her zaman KARISIKTIR.
  int _pickRandomDifficultyForLevel(int level) {
    final roll = _rng.nextInt(100);
    if (level <= 2) {
      if (roll < 55) return 1;
      if (roll < 90) return 2;
      return 3;
    } else if (level <= 5) {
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
    String? specificTopicId,
    MainGroup? specificGroup,
  }) {
    List<BilsemTopic> pool = kAllTopics;
    if (specificTopicId != null) {
      pool = kAllTopics.where((t) => t.id == specificTopicId).toList();
    } else if (specificGroup != null) {
      pool = kAllTopics.where((t) => t.group == specificGroup).toList();
    }

    final List<QuizQuestion> result = [];
    for (int i = 0; i < count; i++) {
      final topic = pool[_rng.nextInt(pool.length)];
      final diff = _pickRandomDifficultyForLevel(userLevel);
      result.add(_buildForTopic(topic, diff));
    }
    result.shuffle(_rng);
    return result;
  }

  QuizQuestion _buildForTopic(BilsemTopic topic, int diff) {
    switch (topic.id) {
      case 'rotation':
        return _genRotation(diff);
      case 'reflection':
        return _genReflection(diff);
      case 'cubes':
        return _genCubes(diff);
      case 'shadow':
        return _genShadow(diff);
      case 'matrix':
        return _genMatrix(diff);
      case 'pattern':
        return _genPattern(diff);
      case 'odd_one':
        return _genOddOne(diff);
      case 'analogy':
        return _genAnalogy(diff);
      case 'number_series':
        return _genNumberSeries(diff);
      case 'cipher':
        return _genCipher(diff);
      case 'scale':
        return _genScale(diff);
      case 'part_whole':
        return _genPartWhole(diff);
      case 'memory':
        return _genMemory(diff);
      case 'attention':
        return _genAttention(diff);
      case 'verbal':
      default:
        return _genVerbal(diff);
    }
  }

  // 1. DONDURME (Asimetrik + Kirmizi Yon Noktali -> %100 Net)
  QuizQuestion _genRotation(int diff) {
    final shapeId = _rng.nextInt(4);
    final startRot = _rng.nextInt(4);
    final steps = diff == 1 ? 1 : (diff == 2 ? 2 : 3);
    final degrees = steps * 90;
    final targetRot = (startRot + steps) % 4;
    final color = _palette[_rng.nextInt(_palette.length)];

    final qVis = VisualSpec(
      type: VisualType.asymmetricShape,
      shapeId: shapeId,
      rotationQuarter: startRot,
      primaryColor: color,
      accentColor: const Color(0xFFEF4444),
    );

    final options = <VisualSpec>[
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: targetRot,
        primaryColor: color,
        accentColor: const Color(0xFFEF4444),
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: (targetRot + 1) % 4,
        primaryColor: color,
        accentColor: const Color(0xFFEF4444),
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: (targetRot + 2) % 4,
        primaryColor: color,
        accentColor: const Color(0xFFEF4444),
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: targetRot,
        flipX: true,
        primaryColor: color,
        accentColor: const Color(0xFFEF4444),
      ),
    ];

    return _shuffleOptions(
      topicId: 'rotation',
      group: MainGroup.visual,
      prompt: 'Şekli saat yönünde $degrees° döndürürsek hangisi oluşur? (Kırmızı noktayı takip et!)',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Kırmızı yön noktası saat yönünde $steps çeyrek tur ($degrees°) ilerler.',
    );
  }

  // 2. AYNA YANSIMASI
  QuizQuestion _genReflection(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = _palette[_rng.nextInt(_palette.length)];

    final qVis = VisualSpec(
      type: VisualType.asymmetricShape,
      shapeId: shapeId,
      rotationQuarter: rot,
      primaryColor: color,
      accentColor: const Color(0xFFF59E0B),
    );

    final options = <VisualSpec>[
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: rot,
        flipX: true,
        primaryColor: color,
        accentColor: const Color(0xFFF59E0B),
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: (rot + 1) % 4,
        primaryColor: color,
        accentColor: const Color(0xFFF59E0B),
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: (rot + 2) % 4,
        primaryColor: color,
        accentColor: const Color(0xFFF59E0B),
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: (rot + 3) % 4,
        flipX: true,
        primaryColor: color,
        accentColor: const Color(0xFFF59E0B),
      ),
    ];

    return _shuffleOptions(
      topicId: 'reflection',
      group: MainGroup.visual,
      prompt: 'Bu şeklin sağdaki aynadaki yansıması hangisidir?',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Ayna yansımasında şeklin sağ ve sol tarafları yer değiştirir.',
    );
  }

  // 3. 3D KUP SAYMA
  QuizQuestion _genCubes(int diff) {
    // 2x2 tabanda yukseklikler (toplam kup sayisi)
    final maxH = diff == 1 ? 2 : (diff == 2 ? 3 : 4);
    final h0 = 1 + _rng.nextInt(maxH);
    final h1 = 1 + _rng.nextInt(maxH);
    final h2 = 1 + _rng.nextInt(maxH);
    final h3 = _rng.nextInt(maxH); // on kose 0 olabilir
    final total = h0 + h1 + h2 + h3;

    final qVis = VisualSpec(
      type: VisualType.cubeStack,
      data: [h0, h1, h2, h3],
    );

    final answers = <int>{total};
    while (answers.length < 4) {
      final candidate = total + _rng.nextInt(5) - 2;
      if (candidate > 0) answers.add(candidate);
    }
    final list = answers.toList();
    list.remove(total);
    list.insert(0, total);

    return _shuffleOptions(
      topicId: 'cubes',
      group: MainGroup.visual,
      prompt: 'Bu 3 boyutlu yapıda görünmeyenler dahil toplam kaç küp vardır?',
      difficulty: diff,
      qVis: qVis,
      options: list.map((n) => VisualSpec(type: VisualType.textBadge, text: '$n')).toList(),
      explanation: 'Sütunlardaki küp sayıları toplamı: $h0 + $h1 + $h2 + $h3 = $total küp.',
    );
  }

  // 4. GOLGE & SILUET
  QuizQuestion _genShadow(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = _palette[_rng.nextInt(_palette.length)];

    final qVis = VisualSpec(
      type: VisualType.asymmetricShape,
      shapeId: shapeId,
      rotationQuarter: rot,
      primaryColor: color,
      accentColor: const Color(0xFFEF4444),
    );

    final options = <VisualSpec>[
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: rot,
        silhouette: true,
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: (shapeId + 1) % 4,
        rotationQuarter: rot,
        silhouette: true,
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: (rot + 1) % 4,
        silhouette: true,
      ),
      VisualSpec(
        type: VisualType.asymmetricShape,
        shapeId: shapeId,
        rotationQuarter: rot,
        flipX: true,
        silhouette: true,
      ),
    ];

    return _shuffleOptions(
      topicId: 'shadow',
      group: MainGroup.visual,
      prompt: 'Yukarıdaki şeklin tam gölgesi (silüeti) hangisidir?',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Gölge, şeklin yönü ve kenar hatlarıyla birebir aynı olmalıdır.',
    );
  }

  // 5. MATRIS TAMAMLAMA (3x3)
  QuizQuestion _genMatrix(int diff) {
    // Her satirda 3 farkli sekil (0,1,2) ve renk donusumu
    final shift = diff == 1 ? 0 : 1;
    final grid = <int>[];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        grid.add((c + r * shift) % 3);
      }
    }
    final correctShape = grid[8];
    grid[8] = -1; // Soru isareti

    final qVis = VisualSpec(type: VisualType.matrixGrid, data: grid);
    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: correctShape, primaryColor: _palette[correctShape]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (correctShape + 1) % 3, primaryColor: _palette[(correctShape + 1) % 3]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (correctShape + 2) % 3, primaryColor: _palette[(correctShape + 2) % 3]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: 3, primaryColor: _palette[3]),
    ];

    return _shuffleOptions(
      topicId: 'matrix',
      group: MainGroup.logic,
      prompt: 'Matristeki soru işareti (?) yerine hangi şekil gelmelidir?',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Her satırdaki şekil sırası belirli bir kurala göre tekrar eder.',
    );
  }

  // 6. SEKIL ORUNTUSU
  QuizQuestion _genPattern(int diff) {
    final cycleLen = diff == 1 ? 2 : 3;
    final seq = List.generate(5, (i) => i % cycleLen);
    final nextVal = 5 % cycleLen;

    final qVis = VisualSpec(type: VisualType.patternRow, data: seq);
    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: nextVal, primaryColor: _palette[nextVal]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (nextVal + 1) % 4, primaryColor: _palette[(nextVal + 1) % 4]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (nextVal + 2) % 4, primaryColor: _palette[(nextVal + 2) % 4]),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (nextVal + 3) % 4, primaryColor: _palette[(nextVal + 3) % 4]),
    ];

    return _shuffleOptions(
      topicId: 'pattern',
      group: MainGroup.logic,
      prompt: 'Örüntüdeki sıradaki şekil hangisi olmalıdır?',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Örüntü her $cycleLen adımda bir kendini tekrar ediyor.',
    );
  }

  // 7. FARKLI OLANI BUL
  QuizQuestion _genOddOne(int diff) {
    final baseShape = _rng.nextInt(4);
    final color = _palette[_rng.nextInt(_palette.length)];

    // 3 secenek ayni seklin donmus hali, 1 secenek ayna yansimasi (farkli!)
    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 0, flipX: true, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 0, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 1, primaryColor: color),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: baseShape, rotationQuarter: 2, primaryColor: color),
    ];

    return _shuffleOptions(
      topicId: 'odd_one',
      group: MainGroup.logic,
      prompt: 'Aşağıdaki şekillerden 3 tanesi aynı şeklin döndürülmüş halidir. FARKLI olanı bul!',
      difficulty: diff,
      qVis: null,
      options: options,
      explanation: 'Diğer 3 şekil sadece döndürülmüştür; doğru cevap ters çevrilmiştir (ayna yansıması).',
    );
  }

  // 8. SEKIL ANALOJISI
  QuizQuestion _genAnalogy(int diff) {
    final s1 = _rng.nextInt(4);
    final s2 = (s1 + 1) % 4;
    final c1 = _palette[0];
    final c2 = _palette[2];

    final qVis = VisualSpec(
      type: VisualType.textBadge,
      text: 'Kural: Şekil 90° döner ve renk değişir',
    );

    final options = <VisualSpec>[
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: 1, primaryColor: c2),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: 0, primaryColor: c1),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s2, rotationQuarter: 2, primaryColor: c2),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: s1, rotationQuarter: 1, primaryColor: c2),
    ];

    return _shuffleOptions(
      topicId: 'analogy',
      group: MainGroup.logic,
      prompt: 'Verilen kurala göre yeni şekil 90° saat yönünde dönüp turuncu olursa hangisi oluşur?',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Analoji kuralı gereği hem 90° döndürme hem renk değişimi birlikte uygulanır.',
    );
  }

  // 9. SAYI DIZILERI
  QuizQuestion _genNumberSeries(int diff) {
    final start = 2 + _rng.nextInt(8);
    final step = diff == 1 ? (2 + _rng.nextInt(4)) : (3 + _rng.nextInt(6));
    List<int> seq;
    int answer;
    String exp;

    if (diff == 3) {
      // Artan fark: +2, +3, +4, +5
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

    final qVis = VisualSpec(
      type: VisualType.textBadge,
      text: '${seq.join('  -  ')}  -  ?',
    );

    final opts = [answer, answer + 2, answer - 1, answer + step].map((n) {
      return VisualSpec(type: VisualType.textBadge, text: '$n');
    }).toList();

    return _shuffleOptions(
      topicId: 'number_series',
      group: MainGroup.numeric,
      prompt: 'Sayı dizisindeki soru işareti (?) yerine hangi sayı gelmelidir?',
      difficulty: diff,
      qVis: qVis,
      options: opts,
      explanation: exp,
    );
  }

  // 10. SIFRELEME
  QuizQuestion _genCipher(int diff) {
    final a = 2 + _rng.nextInt(5);
    final b = 3 + _rng.nextInt(6);
    final ans = diff == 1 ? (a + b) : (a * 2 + b);
    final expr = diff == 1 ? '★ + ▲ = ?' : '★ + ★ + ▲ = ?';

    final qVis = VisualSpec(
      type: VisualType.textBadge,
      text: '★ = $a   |   ▲ = $b\n$expr',
    );

    final opts = [ans, ans + 1, ans + 2, max(1, ans - 2)]
        .map((n) => VisualSpec(type: VisualType.textBadge, text: '$n'))
        .toList();

    return _shuffleOptions(
      topicId: 'cipher',
      group: MainGroup.numeric,
      prompt: 'Sembollerin değerlerine göre işlemin sonucu kaçtır?',
      difficulty: diff,
      qVis: qVis,
      options: opts,
      explanation: 'Sembollerin yerine sayılarını koyduğumuzda sonuç $ans olur.',
    );
  }

  // 11. TERAZI & DENGE
  QuizQuestion _genScale(int diff) {
    final elma = 2 + _rng.nextInt(4);
    final armut = elma * 2;
    final targetCount = diff == 1 ? 1 : (diff == 2 ? 2 : 3);
    final ans = armut * targetCount;

    final qVis = VisualSpec(
      type: VisualType.textBadge,
      text: '🍎 = $elma kg\n🍐 = 🍎 + 🍎\n$targetCount adet 🍐 = ? kg',
    );

    final opts = [ans, ans + elma, max(1, ans - elma), ans + 3]
        .map((n) => VisualSpec(type: VisualType.textBadge, text: '$n kg'))
        .toList();

    return _shuffleOptions(
      topicId: 'scale',
      group: MainGroup.numeric,
      prompt: 'Terazi dengede olduğuna göre soru işareti kaç kg olmalıdır?',
      difficulty: diff,
      qVis: qVis,
      options: opts,
      explanation: '1 armut = $armut kg. $targetCount adet armut = $ans kg eder.',
    );
  }

  // 12. PARCA - BUTUN
  QuizQuestion _genPartWhole(int diff) {
    final missingSlice = _rng.nextInt(4); // 0..3 ceyrek eksik
    final qVis = VisualSpec(
      type: VisualType.pieSlices,
      data: [missingSlice, 1], // 1 = butunden eksik hali goster
      primaryColor: _palette[_rng.nextInt(_palette.length)],
    );

    final options = List.generate(4, (i) {
      final slice = (missingSlice + i) % 4;
      return VisualSpec(
        type: VisualType.pieSlices,
        data: [slice, 0], // 0 = sadece o dilimi goster
        primaryColor: qVis.primaryColor,
      );
    });

    return _shuffleOptions(
      topicId: 'part_whole',
      group: MainGroup.numeric,
      prompt: 'Daireyi tam bir bütün yapmak için hangi eksik parça yerleştirilmelidir?',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Eksik olan çeyrek dilimin yönü dairedeki boşlukla birebir örtüşmelidir.',
    );
  }

  // 13. KISA SURELI HAFIZA
  QuizQuestion _genMemory(int diff) {
    final count = diff == 1 ? 3 : (diff == 2 ? 4 : 5);
    final active = <int>{};
    while (active.length < count) {
      active.add(_rng.nextInt(9));
    }
    final correctList = active.toList()..sort();

    List<int> mutate() {
      final s = Set<int>.from(active);
      s.remove(s.first);
      for (int i = 0; i < 9; i++) {
        if (!active.contains(i)) {
          s.add(i);
          break;
        }
      }
      return s.toList()..sort();
    }

    final qVis = VisualSpec(type: VisualType.memoryGrid, data: correctList);
    final options = <VisualSpec>[
      VisualSpec(type: VisualType.memoryGrid, data: correctList),
      VisualSpec(type: VisualType.memoryGrid, data: mutate()),
      VisualSpec(type: VisualType.memoryGrid, data: correctList.map((e) => (e + 1) % 9).toList()),
      VisualSpec(type: VisualType.memoryGrid, data: correctList.map((e) => (e + 2) % 9).toList()),
    ];

    return _shuffleOptions(
      topicId: 'memory',
      group: MainGroup.verbalMemory,
      prompt: 'Renkli karelerin yerini aklında tut! Hangisi az önce gördüğün tabloydu?',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: '3 saniye boyunca gösterilen renkli karelerin konumu doğru seçenekteki gibidir.',
      isMemory: true,
    );
  }

  // 14. DIKKAT & ODAKLANMA
  QuizQuestion _genAttention(int diff) {
    final shapeId = _rng.nextInt(4);
    final rot = _rng.nextInt(4);
    final color = _palette[_rng.nextInt(_palette.length)];

    final qVis = VisualSpec(
      type: VisualType.asymmetricShape,
      shapeId: shapeId,
      rotationQuarter: rot,
      primaryColor: color,
      accentColor: const Color(0xFF10B981),
    );

    final options = <VisualSpec>[
      qVis,
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: rot, flipX: true, primaryColor: color, accentColor: const Color(0xFF10B981)),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: shapeId, rotationQuarter: (rot + 1) % 4, primaryColor: color, accentColor: const Color(0xFF10B981)),
      VisualSpec(type: VisualType.asymmetricShape, shapeId: (shapeId + 1) % 4, rotationQuarter: rot, primaryColor: color, accentColor: const Color(0xFF10B981)),
    ];

    return _shuffleOptions(
      topicId: 'attention',
      group: MainGroup.verbalMemory,
      prompt: 'Yukarıdaki şeklin BİREBİR AYNISINI dikkatlice bul!',
      difficulty: diff,
      qVis: qVis,
      options: options,
      explanation: 'Dikkat sorularında şeklin hem yönü hem de yeşil işaret noktası birebir aynı olmalıdır.',
    );
  }

  // 15. SOZEL MANTIK
  QuizQuestion _genVerbal(int diff) {
    final bank = [
      ('Kuş : Yuva  ise  Arı : ?', 'Kovan', ['Kovan', 'Deniz', 'Orman', 'Kafes'], 'Kuş yuvada, arı ise kovanda yaşar.'),
      ('Doktor : Hastane  ise  Öğretmen : ?', 'Okul', ['Okul', 'Market', 'Park', 'Fırın'], 'Doktor hastanede, öğretmen okulda çalışır.'),
      ('Gündüz : Güneş  ise  Gece : ?', 'Ay', ['Ay', 'Bulut', 'Yağmur', 'Rüzgar'], 'Gündüz güneş, gece ise ay görünür.'),
      ('Kalem : Yazmak  ise  Makas : ?', 'Kesmek', ['Kesmek', 'Çizmek', 'Boyamak', 'Silmek'], 'Kalem yazmaya, makas kesmeye yarar.'),
      ('Kış : Kar  ise  Yaz : ?', 'Sıcak', ['Sıcak', 'Buz', 'Yaprak', 'Sis'], 'Kış karla, yaz ise sıcakla ilişkilidir.'),
    ];
    final item = bank[_rng.nextInt(bank.length)];

    return _shuffleOptions(
      topicId: 'verbal',
      group: MainGroup.verbalMemory,
      prompt: 'Kelimeler arasındaki ilişkiyi bul ve boşluğu tamamla:',
      difficulty: diff,
      qVis: VisualSpec(type: VisualType.textBadge, text: item.$1),
      options: item.$3.map((t) => VisualSpec(type: VisualType.textBadge, text: t)).toList(),
      explanation: item.$4,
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
    final correctIdx = shuffled.indexOf(correct);

    return QuizQuestion(
      topicId: topicId,
      group: group,
      prompt: prompt,
      difficulty: difficulty,
      questionVisual: qVis,
      options: shuffled,
      correctIndex: correctIdx,
      explanation: explanation,
      isMemory: isMemory,
    );
  }
}

// ============================================================================
// BUYUK VE NET VEKTOREL GORSEL CIZICI (CustomPaint)
// ============================================================================

class VisualRenderer extends StatelessWidget {
  final VisualSpec spec;
  final double size;

  const VisualRenderer({super.key, required this.spec, required this.size});

  @override
  Widget build(BuildContext context) {
    if (spec.type == VisualType.textBadge) {
      return Container(
        width: size,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC7D2FE), width: 2),
        ),
        child: Text(
          spec.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: size > 150 ? 22 : 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E293B),
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BilsemPainter(spec),
      ),
    );
  }
}

class _BilsemPainter extends CustomPainter {
  final VisualSpec spec;
  _BilsemPainter(this.spec);

  @override
  void paint(Canvas canvas, Size size) {
    switch (spec.type) {
      case VisualType.asymmetricShape:
        _drawAsymmetric(canvas, size, spec.shapeId, spec.rotationQuarter, spec.flipX, spec.silhouette, spec.primaryColor, spec.accentColor);
        break;
      case VisualType.matrixGrid:
        _drawMatrix(canvas, size);
        break;
      case VisualType.patternRow:
        _drawPattern(canvas, size);
        break;
      case VisualType.cubeStack:
        _drawCubes(canvas, size);
        break;
      case VisualType.pieSlices:
        _drawPie(canvas, size);
        break;
      case VisualType.memoryGrid:
        _drawMemoryGrid(canvas, size);
        break;
      case VisualType.textBadge:
        break;
    }
  }

  /// Donmenin %100 anlasilmasi icin asimetrik sekiller + belirgin yon noktasi
  void _drawAsymmetric(Canvas canvas, Size size, int shapeId, int rotQ, bool flipX, bool silhouette, Color mainColor, Color accent) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    if (flipX) canvas.scale(-1, 1);
    canvas.rotate(rotQ * pi / 2);

    final r = size.width * 0.38;
    final fillPaint = Paint()
      ..color = silhouette ? const Color(0xFF0F172A) : mainColor
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    if (shapeId == 0) {
      // Kalin L-Blok
      path.moveTo(-r, -r);
      path.lineTo(-r * 0.2, -r);
      path.lineTo(-r * 0.2, r * 0.2);
      path.lineTo(r, r * 0.2);
      path.lineTo(r, r);
      path.lineTo(-r, r);
      path.close();
    } else if (shapeId == 1) {
      // Bayrakli Ok
      path.moveTo(0, -r);
      path.lineTo(r * 0.85, 0);
      path.lineTo(r * 0.25, 0);
      path.lineTo(r * 0.25, r);
      path.lineTo(-r * 0.65, r);
      path.lineTo(-r * 0.65, r * 0.35);
      path.lineTo(-r * 0.25, r * 0.35);
      path.lineTo(-r * 0.25, 0);
      path.lineTo(-r * 0.85, 0);
      path.close();
    } else if (shapeId == 2) {
      // Basamakli P Sekli
      path.moveTo(-r * 0.8, -r);
      path.lineTo(r * 0.8, -r);
      path.lineTo(r * 0.8, 0);
      path.lineTo(-r * 0.1, 0);
      path.lineTo(-r * 0.1, r);
      path.lineTo(-r * 0.8, r);
      path.close();
    } else {
      // Asimetrik Yelken / Ucgen
      path.moveTo(-r * 0.7, -r);
      path.lineTo(r, r * 0.4);
      path.lineTo(r * 0.2, r);
      path.lineTo(-r * 0.7, r);
      path.close();
    }

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Yon takip noktasi (Siluette cizilmez)
    if (!silhouette) {
      final dotPaint = Paint()..color = accent;
      final dotBorder = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.025;
      final dotPos = Offset(-r * 0.55, -r * 0.55);
      canvas.drawCircle(dotPos, size.width * 0.085, dotPaint);
      canvas.drawCircle(dotPos, size.width * 0.085, dotBorder);
    }

    canvas.restore();
  }

  void _drawMatrix(Canvas canvas, Size size) {
    final cell = size.width / 3;
    final gridPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < 9; i++) {
      final r = i ~/ 3;
      final c = i % 3;
      final rect = Rect.fromLTWH(c * cell, r * cell, cell, cell);
      canvas.drawRect(rect, gridPaint);

      final val = spec.data[i];
      if (val == -1) {
        final tp = TextPainter(
          text: const TextSpan(
            text: '?',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF4F46E5)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
      } else {
        canvas.save();
        canvas.translate(rect.left, rect.top);
        _drawAsymmetric(
          canvas,
          Size(cell, cell),
          val,
          0,
          false,
          false,
          QuestionGenerator._palette[val % 5],
          const Color(0xFFEF4444),
        );
        canvas.restore();
      }
    }
  }

  void _drawPattern(Canvas canvas, Size size) {
    final count = spec.data.length + 1;
    final cell = size.width / count;
    final top = (size.height - cell) / 2;

    for (int i = 0; i < count; i++) {
      final rect = Rect.fromLTWH(i * cell, top, cell, cell);
      if (i == count - 1) {
        final tp = TextPainter(
          text: const TextSpan(
            text: '?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF4F46E5)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
      } else {
        final val = spec.data[i];
        canvas.save();
        canvas.translate(rect.left, rect.top);
        _drawAsymmetric(
          canvas,
          Size(cell, cell),
          val,
          0,
          false,
          false,
          QuestionGenerator._palette[val % 5],
          const Color(0xFFEF4444),
        );
        canvas.restore();
      }
    }
  }

  void _drawCubes(Canvas canvas, Size size) {
    // 2x2 izometrik kup yigini: data = [arka, sol, sag, on]
    final h = spec.data;
    final unit = size.width * 0.16;
    final origin = Offset(size.width / 2, size.height * 0.78);

    void drawSingleCube(double gx, double gy, double gz) {
      final cx = origin.dx + (gx - gy) * unit * 0.86;
      final cy = origin.dy + (gx + gy) * unit * 0.5 - gz * unit;

      final top = Path()
        ..moveTo(cx, cy - unit)
        ..lineTo(cx + unit * 0.86, cy - unit * 0.5)
        ..lineTo(cx, cy)
        ..lineTo(cx - unit * 0.86, cy - unit * 0.5)
        ..close();

      final left = Path()
        ..moveTo(cx - unit * 0.86, cy - unit * 0.5)
        ..lineTo(cx, cy)
        ..lineTo(cx, cy + unit)
        ..lineTo(cx - unit * 0.86, cy + unit * 0.5)
        ..close();

      final right = Path()
        ..moveTo(cx + unit * 0.86, cy - unit * 0.5)
        ..lineTo(cx, cy)
        ..lineTo(cx, cy + unit)
        ..lineTo(cx + unit * 0.86, cy + unit * 0.5)
        ..close();

      final stroke = Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawPath(top, Paint()..color = const Color(0xFF60A5FA));
      canvas.drawPath(left, Paint()..color = const Color(0xFF2563EB));
      canvas.drawPath(right, Paint()..color = const Color(0xFF1D4ED8));
      canvas.drawPath(top, stroke);
      canvas.drawPath(left, stroke);
      canvas.drawPath(right, stroke);
    }

    // Arkadan one dogru cizim sirasi
    final coords = [
      (0.0, 0.0, h[0]),
      (0.0, 1.0, h[1]),
      (1.0, 0.0, h[2]),
      (1.0, 1.0, h[3]),
    ];
    for (final c in coords) {
      for (int z = 0; z < c.$3; z++) {
        drawSingleCube(c.$1, c.$2, z.toDouble());
      }
    }
  }

  void _drawPie(Canvas canvas, Size size) {
    final targetSlice = spec.data[0];
    final isWholeWithHole = spec.data[1] == 1;
    final rect = Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: size.width * 0.4);
    final fill = Paint()..color = spec.primaryColor;
    final stroke = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    for (int i = 0; i < 4; i++) {
      final shouldDraw = isWholeWithHole ? (i != targetSlice) : (i == targetSlice);
      if (shouldDraw) {
        canvas.drawArc(rect, i * pi / 2, pi / 2, true, fill);
        canvas.drawArc(rect, i * pi / 2, pi / 2, true, stroke);
      }
    }
  }

  void _drawMemoryGrid(Canvas canvas, Size size) {
    final cell = size.width / 3;
    for (int i = 0; i < 9; i++) {
      final r = i ~/ 3;
      final c = i % 3;
      final rect = Rect.fromLTWH(c * cell + 3, r * cell + 3, cell - 6, cell - 6);
      final isActive = spec.data.contains(i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()..color = isActive ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BilsemPainter oldDelegate) => true;
}

// ============================================================================
// ANA KABUK (3 SADE SEKME: ANA SAYFA, ALANLAR, VELI)
// ============================================================================

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final ProgressManager _progress = ProgressManager();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _progress.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final pages = [
          HomeTab(progress: _progress),
          TopicsTab(progress: _progress),
          ParentTab(progress: _progress),
        ];

        return Scaffold(
          body: SafeArea(child: pages[_tab]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Ana Sayfa'),
              NavigationDestination(icon: Icon(Icons.category_rounded), label: 'Alanlar'),
              NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Veli'),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// 1. ANA SAYFA (SADE, LEVEL + GUNLUK 20 SORU + GENEL DENEME)
// ============================================================================

class HomeTab extends StatelessWidget {
  final ProgressManager progress;
  const HomeTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final missionDone = progress.dailyMissionSolved >= 20;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Ust Baslik & Seri
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bilsem Plus', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                Text('Sade, net ve eğlenceli zeka antrenmanı', style: TextStyle(color: Color(0xFF64748B))),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded, color: Color(0xFFEA580C), size: 20),
                  const SizedBox(width: 4),
                  Text('${progress.streak} Gün', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFEA580C))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Level Karti
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF6366F1)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Seviye ${progress.level}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                  Text('${progress.xpInCurrentLevel} / 100 XP', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.xpInCurrentLevel / 100,
                  minHeight: 10,
                  backgroundColor: Colors.white24,
                  color: const Color(0xFFFDE047),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Seviye yükseldikçe soru havuzu otomatik olarak zorlaşır.',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Gunluk 20 Soruluk Gorev Karti
        _ActionCard(
          title: 'Günlük 20 Soruluk Görev',
          subtitle: missionDone
              ? 'Bugünkü 20 soruluk görev tamamlandı! Harikasın!'
              : 'İlerleme: ${progress.dailyMissionSolved} / 20 soru (Karışık zorluk)',
          icon: Icons.flag_rounded,
          color: const Color(0xFF16A34A),
          badge: '${progress.dailyMissionSolved}/20',
          onTap: () {
            final remaining = max(5, 20 - progress.dailyMissionSolved);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuizScreen(
                  title: 'Günlük Görev',
                  progress: progress,
                  questionCount: remaining,
                  isDailyMission: true,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),

        // Gunluk Genel Deneme Testi
        _ActionCard(
          title: 'Günlük Genel Deneme',
          subtitle: progress.dailyExamDone
              ? 'Bugünkü deneme tamamlandı. Tekrar çözebilirsin.'
              : 'Tüm 15 alandan karışık 15 soruluk gerçek deneme',
          icon: Icons.emoji_events_rounded,
          color: const Color(0xFFEA580C),
          badge: progress.dailyExamDone ? 'Tamam' : '15 Soru',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuizScreen(
                  title: 'Günlük Genel Deneme',
                  progress: progress,
                  questionCount: 15,
                  isDailyExam: true,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        const Text('4 Ana Kategoriye Hızlı Erişim', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
        const SizedBox(height: 12),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: MainGroup.values.map((g) {
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(
                      title: groupTitle(g),
                      progress: progress,
                      questionCount: 10,
                      filterGroup: g,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(groupIcon(g), color: groupColor(g), size: 28),
                    Text(groupTitle(g), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String badge;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(badge, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 2. ALANLAR SEKMESI (4 ANA GRUP ALTINDA 15 ALAN)
// ============================================================================

class TopicsTab extends StatelessWidget {
  final ProgressManager progress;
  const TopicsTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('15 BİLSEM Alanı', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        const Text('Kolay erişim için 4 ana grupta toplandı.', style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 18),
        ...MainGroup.values.map((g) {
          final topics = kAllTopics.where((t) => t.group == g).toList();
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ExpansionTile(
              initiallyExpanded: g == MainGroup.visual,
              leading: Icon(groupIcon(g), color: groupColor(g)),
              title: Text(groupTitle(g), style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${topics.length} soru tipi'),
              children: topics.map((t) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: t.color.withOpacity(0.12),
                    child: Icon(t.icon, color: t.color, size: 20),
                  ),
                  title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(t.subtitle, style: const TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.play_arrow_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          title: t.title,
                          progress: progress,
                          questionCount: 10,
                          filterTopicId: t.id,
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }
}

// ============================================================================
// 3. VELI EKRANI
// ============================================================================

class ParentTab extends StatelessWidget {
  final ProgressManager progress;
  const ParentTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final acc = progress.totalSolved == 0 ? 0 : ((progress.totalCorrect / progress.totalSolved) * 100).round();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Veli Takip Paneli', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _StatBox(label: 'Seviye', value: 'Lv. ${progress.level}', color: const Color(0xFF4F46E5))),
            const SizedBox(width: 10),
            Expanded(child: _StatBox(label: 'Çözülen', value: '${progress.totalSolved}', color: const Color(0xFF0284C7))),
            const SizedBox(width: 10),
            Expanded(child: _StatBox(label: 'Başarı', value: '%$acc', color: const Color(0xFF16A34A))),
          ],
        ),
        const SizedBox(height: 22),
        const Text('Alan Bazlı Başarı', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        ...MainGroup.values.map((g) {
          final s = progress.groupSolved[g.name] ?? 0;
          final c = progress.groupCorrect[g.name] ?? 0;
          final ratio = s == 0 ? 0.0 : c / s;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(groupTitle(g), style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('$c / $s doğru (%${(ratio * 100).round()})', style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    color: groupColor(g),
                    backgroundColor: const Color(0xFFE2E8F0),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await progress.resetAll();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tüm istatistikler sıfırlandı.')),
              );
            }
          },
          icon: const Icon(Icons.refresh_rounded, color: Colors.red),
          label: const Text('İstatistikleri Sıfırla', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBox({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        ],
      ),
    );
  }
}

// ============================================================================
// SINAV / SORU COZUM EKRANI (BUYUK GORSELLER)
// ============================================================================

class QuizScreen extends StatefulWidget {
  final String title;
  final ProgressManager progress;
  final int questionCount;
  final String? filterTopicId;
  final MainGroup? filterGroup;
  final bool isDailyMission;
  final bool isDailyExam;

  const QuizScreen({
    super.key,
    required this.title,
    required this.progress,
    required this.questionCount,
    this.filterTopicId,
    this.filterGroup,
    this.isDailyMission = false,
    this.isDailyExam = false,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int? _selected;
  int _correctCount = 0;
  bool _hideMemoryQuestion = false;
  Timer? _memoryTimer;

  @override
  void initState() {
    super.initState();
    _questions = QuestionGenerator().generateSet(
      count: widget.questionCount,
      userLevel: widget.progress.level,
      specificTopicId: widget.filterTopicId,
      specificGroup: widget.filterGroup,
    );
    _checkMemoryTimer();
  }

  @override
  void dispose() {
    _memoryTimer?.cancel();
    super.dispose();
  }

  void _checkMemoryTimer() {
    _memoryTimer?.cancel();
    _hideMemoryQuestion = false;
    if (_questions[_index].isMemory) {
      _memoryTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _hideMemoryQuestion = true);
      });
    }
  }

  Future<void> _selectOption(int i) async {
    if (_selected != null) return;
    final q = _questions[_index];
    final isCorrect = i == q.correctIndex;
    setState(() {
      _selected = i;
      if (isCorrect) _correctCount++;
    });

    await widget.progress.recordAnswer(
      group: q.group,
      isCorrect: isCorrect,
      isDailyMission: widget.isDailyMission,
    );
  }

  Future<void> _next() async {
    if (_index + 1 >= _questions.length) {
      if (widget.isDailyExam) {
        await widget.progress.markDailyExamDone();
      }
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Tebrikler!'),
          content: Text('${_questions.length} soruda $_correctCount doğru yaptın!\nYeni seviyen: Seviye ${widget.progress.level}'),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Ana Sayfaya Dön'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _index++;
      _selected = null;
    });
    _checkMemoryTimer();
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final diffLabel = q.difficulty == 1 ? 'Kolay' : (q.difficulty == 2 ? 'Orta' : 'Zor');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('${_index + 1}/${_questions.length}', style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Ilerleme & Zorluk Etiketi
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (_index + 1) / _questions.length,
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Chip(
                label: Text(diffLabel, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Soru Metni
          Text(
            q.prompt,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 18),

          // Buyuk Soru Gorseli
          if (q.questionVisual != null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
                ),
                child: _hideMemoryQuestion
                    ? const SizedBox(
                        width: 210,
                        height: 210,
                        child: Center(
                          child: Text('Süre doldu!\nAşağıdan doğru tabloyu seç.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      )
                    : VisualRenderer(spec: q.questionVisual!, size: 210),
              ),
            ),
          const SizedBox(height: 20),

          // 2x2 Buyuk Secenek Kartlari
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: q.options.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, i) {
              Color border = const Color(0xFFE2E8F0);
              Color bg = Colors.white;
              if (_selected != null) {
                if (i == q.correctIndex) {
                  border = const Color(0xFF16A34A);
                  bg = const Color(0xFFF0FDF4);
                } else if (i == _selected) {
                  border = const Color(0xFFEF4444);
                  bg = const Color(0xFFFEF2F2);
                }
              }

              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _selectOption(i),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border, width: 2.5),
                  ),
                  child: Center(
                    child: VisualRenderer(spec: q.options[i], size: 115),
                  ),
                ),
              );
            },
          ),

          if (_selected != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(q.explanation, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _next,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: Text(_index + 1 >= _questions.length ? 'Testi Bitir' : 'Sonraki Soru'),
            ),
          ],
        ],
      ),
    );
  }
}
