import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  BilsemTopic(id: 'rotation', title: 'Döndürme', subtitle: '90°, 180°, 270° yön bulma', group: MainGroup.visual, icon: Icons.rotate_right_rounded, color: Color(0xFF7C3AED)),
  BilsemTopic(id: 'reflection', title: 'Ayna Yansıması', subtitle: 'Yatay ve dikey simetri', group: MainGroup.visual, icon: Icons.flip_rounded, color: Color(0xFF9333EA)),
  BilsemTopic(id: 'cubes', title: '3D Küp Sayma', subtitle: 'Gizli küpleri hesapla', group: MainGroup.visual, icon: Icons.view_in_ar_rounded, color: Color(0xFF6D28D9)),
  BilsemTopic(id: 'top_view', title: 'Üstten Bakış', subtitle: 'Küp yapısının üst görünümü', group: MainGroup.visual, icon: Icons.layers_rounded, color: Color(0xFF5B21B6)),
  BilsemTopic(id: 'paper_fold', title: 'Kağıt Katlama', subtitle: 'Katla, del ve açılmış halini bul', group: MainGroup.visual, icon: Icons.auto_stories_rounded, color: Color(0xFF8B5CF6)),
  BilsemTopic(id: 'shadow', title: 'Gölge & Silüet', subtitle: 'Doğru gölgeyi eşleştir', group: MainGroup.visual, icon: Icons.contrast_rounded, color: Color(0xFFA855F7)),
  BilsemTopic(id: 'matrix', title: 'Matris Tamamlama', subtitle: 'Eksik kareyi bul', group: MainGroup.logic, icon: Icons.grid_view_rounded, color: Color(0xFFC026D3)),
  BilsemTopic(id: 'pattern', title: 'Şekil Örüntüsü', subtitle: 'Sıradaki şekli tahmin et', group: MainGroup.logic, icon: Icons.linear_scale_rounded, color: Color(0xFFD946EF)),
  BilsemTopic(id: 'pattern_fill', title: 'Desen Tamamlama', subtitle: 'Eksik deseni yerine koy', group: MainGroup.logic, icon: Icons.dashboard_customize_rounded, color: Color(0xFF7E22CE)),
  BilsemTopic(id: 'odd_one', title: 'Farklı Olanı Bul', subtitle: 'Kuralı bozan şekil', group: MainGroup.logic, icon: Icons.rule_rounded, color: Color(0xFFDB2777)),
  BilsemTopic(id: 'analogy', title: 'Şekil Analojisi', subtitle: 'İlişkiyi diğerine uygula', group: MainGroup.logic, icon: Icons.compare_arrows_rounded, color: Color(0xFFE11D48)),
  BilsemTopic(id: 'number_series', title: 'Sayı Dizileri', subtitle: 'Artış kuralını çöz', group: MainGroup.numeric, icon: Icons.looks_one_rounded, color: Color(0xFFEA580C)),
  BilsemTopic(id: 'cipher', title: 'Şifreleme', subtitle: 'Sembol-sayı eşleştirme', group: MainGroup.numeric, icon: Icons.vpn_key_rounded, color: Color(0xFFD97706)),
  BilsemTopic(id: 'scale', title: 'Terazi & Denge', subtitle: 'Ağırlık mantığı kur', group: MainGroup.numeric, icon: Icons.balance_rounded, color: Color(0xFFCA8A04)),
  BilsemTopic(id: 'part_whole', title: 'Parça - Bütün', subtitle: 'Eksik dilimleri tamamla', group: MainGroup.numeric, icon: Icons.pie_chart_rounded, color: Color(0xFF9333EA)),
  BilsemTopic(id: 'memory', title: 'Görsel Hafıza', subtitle: '3 saniye bak ve hatırla', group: MainGroup.verbalMemory, icon: Icons.psychology_rounded, color: Color(0xFF16A34A)),
  BilsemTopic(id: 'attention', title: 'Dikkat & Odaklanma', subtitle: 'Aynısını hızla yakala', group: MainGroup.verbalMemory, icon: Icons.center_focus_strong_rounded, color: Color(0xFF059669)),
  BilsemTopic(id: 'verbal', title: 'Sözel Mantık', subtitle: 'Kelime ilişkisi ve sıralama', group: MainGroup.verbalMemory, icon: Icons.menu_book_rounded, color: Color(0xFF6366F1)),
];

String groupTitle(MainGroup g) {
  switch (g) {
    case MainGroup.visual:
      return 'Görsel & Uzamsal';
    case MainGroup.logic:
      return 'Mantık & Desen';
    case MainGroup.numeric:
      return 'Sayısal & Parça-Bütün';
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
      return const Color(0xFF7C3AED);
    case MainGroup.logic:
      return const Color(0xFFC026D3);
    case MainGroup.numeric:
      return const Color(0xFFEA580C);
    case MainGroup.verbalMemory:
      return const Color(0xFF6366F1);
  }
}

enum VisualType {
  asymmetricShape,
  matrixGrid,
  patternRow,
  cubeStack,
  pieSlices,
  textBadge,
  memoryGrid,
  analogyPair,
  topViewGrid,
  paperFold,
  patternGrid,
}

class VisualSpec {
  final VisualType type;
  final int shapeId;
  final int rotationQuarter;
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
    this.primaryColor = const Color(0xFF7C3AED),
    this.accentColor = const Color(0xFFEF4444),
    this.data = const [],
    this.text = '',
  });
}

class QuizQuestion {
  final String topicId;
  final MainGroup group;
  final String prompt;
  final int difficulty;
  final VisualSpec? questionVisual;
  final VisualSpec? referenceVisual;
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
    this.referenceVisual,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.isMemory = false,
  });
}

class ProgressManager extends ChangeNotifier {
  String playerName = '';
  int xp = 0;
  int grade = 2;
  int totalSolved = 0;
  int totalCorrect = 0;
  int dailyMissionSolved = 0;
  bool dailyExamDone = false;
  int bestSpeedScore = 0;
  int streak = 1;
  String lastDate = '';
  Map<String, int> groupSolved = {};
  Map<String, int> groupCorrect = {};
  Map<String, int> topicSolved = {};
  List<String> mistakeTopicIds = [];

  int get level => (xp ~/ 100) + 1;
  int get xpInCurrentLevel => xp % 100;
  bool get hasPlayerName => playerName.trim().isNotEmpty;
  bool get isDailyMissionLocked => dailyMissionSolved >= 20;

  MainGroup get weakestGroup {
    MainGroup weakest = MainGroup.visual;
    double lowestRatio = 2.0;
    for (final g in MainGroup.values) {
      final s = groupSolved[g.name] ?? 0;
      final c = groupCorrect[g.name] ?? 0;
      final ratio = s == 0 ? 0.5 : (c / s);
      if (ratio < lowestRatio) {
        lowestRatio = ratio;
        weakest = g;
      }
    }
    return weakest;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    playerName = prefs.getString('playerName') ?? '';
    xp = prefs.getInt('xp') ?? 0;
    grade = prefs.getInt('grade') ?? 2;
    totalSolved = prefs.getInt('totalSolved') ?? 0;
    totalCorrect = prefs.getInt('totalCorrect') ?? 0;
    dailyMissionSolved = prefs.getInt('dailyMissionSolved') ?? 0;
    dailyExamDone = prefs.getBool('dailyExamDone') ?? false;
    bestSpeedScore = prefs.getInt('bestSpeedScore') ?? 0;
    streak = prefs.getInt('streak') ?? 1;
    lastDate = prefs.getString('lastDate') ?? '';
    mistakeTopicIds = prefs.getStringList('mistakeTopicIds') ?? [];

    final today = _todayKey();
    if (lastDate != today) {
      dailyMissionSolved = 0;
      dailyExamDone = false;
      if (lastDate.isNotEmpty) streak += 1;
      lastDate = today;
      await _save();
    }

    for (final g in MainGroup.values) {
      groupSolved[g.name] = prefs.getInt('gs_${g.name}') ?? 0;
      groupCorrect[g.name] = prefs.getInt('gc_${g.name}') ?? 0;
    }
    for (final t in kAllTopics) {
      topicSolved[t.id] = prefs.getInt('ts_${t.id}') ?? 0;
    }
    notifyListeners();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> setPlayerName(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    playerName = clean;
    await _save();
    notifyListeners();
  }

  Future<void> setGrade(int newGrade) async {
    grade = newGrade;
    await _save();
    notifyListeners();
  }

  Future<void> recordAnswer({
    required String topicId,
    required MainGroup group,
    required bool isCorrect,
    required bool isDailyMission,
    bool isMistakeReview = false,
  }) async {
    totalSolved += 1;
    groupSolved[group.name] = (groupSolved[group.name] ?? 0) + 1;
    topicSolved[topicId] = (topicSolved[topicId] ?? 0) + 1;

    if (isCorrect) {
      totalCorrect += 1;
      xp += 15;
      groupCorrect[group.name] = (groupCorrect[group.name] ?? 0) + 1;
      if (isMistakeReview) mistakeTopicIds.remove(topicId);
    } else {
      xp += 3;
      if (mistakeTopicIds.length < 30) mistakeTopicIds.add(topicId);
    }

    if (isDailyMission && dailyMissionSolved < 20) dailyMissionSolved += 1;
    await _save();
    notifyListeners();
  }

  Future<void> markDailyExamDone() async {
    dailyExamDone = true;
    xp += 40;
    await _save();
    notifyListeners();
  }

  Future<void> updateSpeedScore(int score) async {
    if (score > bestSpeedScore) bestSpeedScore = score;
    xp += score * 5;
    await _save();
    notifyListeners();
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = playerName;
    await prefs.clear();
    playerName = savedName;
    xp = 0;
    totalSolved = 0;
    totalCorrect = 0;
    dailyMissionSolved = 0;
    dailyExamDone = false;
    bestSpeedScore = 0;
    streak = 1;
    lastDate = _todayKey();
    groupSolved.clear();
    groupCorrect.clear();
    topicSolved.clear();
    mistakeTopicIds.clear();
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('playerName', playerName);
    await prefs.setInt('xp', xp);
    await prefs.setInt('grade', grade);
    await prefs.setInt('totalSolved', totalSolved);
    await prefs.setInt('totalCorrect', totalCorrect);
    await prefs.setInt('dailyMissionSolved', dailyMissionSolved);
    await prefs.setBool('dailyExamDone', dailyExamDone);
    await prefs.setInt('bestSpeedScore', bestSpeedScore);
    await prefs.setInt('streak', streak);
    await prefs.setString('lastDate', lastDate);
    await prefs.setStringList('mistakeTopicIds', mistakeTopicIds);
    for (final g in MainGroup.values) {
      await prefs.setInt('gs_${g.name}', groupSolved[g.name] ?? 0);
      await prefs.setInt('gc_${g.name}', groupCorrect[g.name] ?? 0);
    }
    for (final t in kAllTopics) {
      await prefs.setInt('ts_${t.id}', topicSolved[t.id] ?? 0);
    }
  }
}
