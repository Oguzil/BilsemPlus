import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BilsemTopic {
  final String id;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  const BilsemTopic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });
}

const kBilsemTopics = [
  BilsemTopic(
    id: 'top_view',
    title: 'Üstten Görünüm',
    subtitle: 'Halka kule ve renkli küp ızgaraları',
    color: Color(0xFF7C3AED),
    icon: Icons.layers_rounded,
  ),
  BilsemTopic(
    id: 'paper_fold',
    title: 'Kağıt Katlama',
    subtitle: 'Katlama okları, kesik çizgiler ve delikler',
    color: Color(0xFF6D28D9),
    icon: Icons.content_cut_rounded,
  ),
  BilsemTopic(
    id: 'memory_grid',
    title: 'Görsel Hafıza',
    subtitle: '5 sn ezberle, şıklardan bul',
    color: Color(0xFF9333EA),
    icon: Icons.grid_view_rounded,
  ),
  BilsemTopic(
    id: 'balance',
    title: 'Terazi & Denge',
    subtitle: 'Satır kaymasız eşitlik mantığı',
    color: Color(0xFF5B21B6),
    icon: Icons.scale_rounded,
  ),
  BilsemTopic(
    id: 'number_seq',
    title: 'Sayı Dizileri',
    subtitle: 'Kutucuklu örüntü ve artış kuralı',
    color: Color(0xFF8B5CF6),
    icon: Icons.format_list_numbered_rounded,
  ),
  BilsemTopic(
    id: 'pattern_fill',
    title: 'Desen Tamamlama',
    subtitle: '2×2 komşu parça eşleştirme',
    color: Color(0xFFA855F7),
    icon: Icons.extension_rounded,
  ),
  BilsemTopic(
    id: 'cube_face',
    title: 'Küp Yüzü',
    subtitle: 'Sabit üst yüz ve yan renk ilişkisi',
    color: Color(0xFF4C1D95),
    icon: Icons.view_in_ar_rounded,
  ),
  BilsemTopic(
    id: 'cipher',
    title: 'Harf-Rakam Şifre',
    subtitle: 'Karışık gruplardan şifre çözme',
    color: Color(0xFF7E22CE),
    icon: Icons.password_rounded,
  ),
  BilsemTopic(
    id: 'analogy',
    title: 'Görsel Analoji',
    subtitle: 'Ölçek ve dönüşüm ilişkisi',
    color: Color(0xFF6366F1),
    icon: Icons.compare_arrows_rounded,
  ),
  BilsemTopic(
    id: 'matrix_3x3',
    title: '3×3 Matris',
    subtitle: '2×2 alt bölmeli tablo tamamlama',
    color: Color(0xFF581C87),
    icon: Icons.apps_rounded,
  ),
];

enum QuestionKind {
  topViewRings,
  topViewCubes,
  balanceLines,
  numberBoxes,
  memoryGrid,
  paperFold,
  patternCompletion,
  cubeFace,
  cipherMatch,
  visualAnalogy,
  matrix3x3,
}

class BilsemQuestion {
  final String id;
  final String topicId;
  final QuestionKind kind;
  final String prompt;
  final String hint;
  final String explanation;
  final List<String> optionLabels;
  final int correctIndex;
  final Map<String, dynamic> payload;
  final List> optionPayloads;
  final bool isMemoryQuestion;

  const BilsemQuestion({
    required this.id,
    required this.topicId,
    required this.kind,
    required this.prompt,
    required this.hint,
    required this.explanation,
    required this.optionLabels,
    required this.correctIndex,
    required this.payload,
    required this.optionPayloads,
    this.isMemoryQuestion = false,
  });
}

class AnswerRecord {
  final int index;
  final String topicId;
  final String prompt;
  final String explanation;
  final int? selectedIndex;
  final int correctIndex;
  final int elapsedSeconds;

  const AnswerRecord({
    required this.index,
    required this.topicId,
    required this.prompt,
    required this.explanation,
    required this.selectedIndex,
    required this.correctIndex,
    required this.elapsedSeconds,
  });

  bool get isCorrect => selectedIndex == correctIndex;
  bool get isBlank => selectedIndex == null;

  String get selectedLetter =>
      selectedIndex == null ? '-' : String.fromCharCode(65 + selectedIndex!);
  String get correctLetter => String.fromCharCode(65 + correctIndex);
}

class ExamHistoryEntry {
  final String title;
  final int correct;
  final int total;
  final int durationSeconds;
  final String dateIso;

  const ExamHistoryEntry({
    required this.title,
    required this.correct,
    required this.total,
    required this.durationSeconds,
    required this.dateIso,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'correct': correct,
        'total': total,
        'durationSeconds': durationSeconds,
        'dateIso': dateIso,
      };

  factory ExamHistoryEntry.fromJson(Map<String, dynamic> j) => ExamHistoryEntry(
        title: j['title'] ?? 'Deneme',
        correct: j['correct'] ?? 0,
        total: j['total'] ?? 20,
        durationSeconds: j['durationSeconds'] ?? 0,
        dateIso: j['dateIso'] ?? '',
      );
}

class LeaderboardEntry {
  final String name;
  final int age;
  final int dailyXp;
  final int weeklyXp;
  final double accuracy;
  final bool isUser;
  final String avatarEmoji;

  const LeaderboardEntry({
    required this.name,
    required this.age,
    required this.dailyXp,
    required this.weeklyXp,
    required this.accuracy,
    required this.isUser,
    required this.avatarEmoji,
  });
}

class ProgressManager extends ChangeNotifier {
  static const _kUserName = 'bilsemgo_user_name';
  static const _kAvatar = 'bilsemgo_avatar';
  static const _kDailyDate = 'bilsemgo_daily_date';
  static const _kDailyCount = 'bilsemgo_daily_count';
  static const _kDailyGeneralDone = 'bilsemgo_daily_general_done';
  static const _kDailyXp = 'bilsemgo_daily_xp';
  static const _kWeeklyXp = 'bilsemgo_weekly_xp';
  static const _kTotalXp = 'bilsemgo_total_xp';
  static const _kTrophies = 'bilsemgo_trophies';
  static const _kTotalCorrect = 'bilsemgo_total_correct';
  static const _kTotalAnswered = 'bilsemgo_total_answered';
  static const _kTotalSeconds = 'bilsemgo_total_seconds';
  static const _kTopicCorrect = 'bilsemgo_topic_correct';
  static const _kTopicTotal = 'bilsemgo_topic_total';
  static const _kSeenIds = 'bilsemgo_seen_ids';
  static const _kHistory = 'bilsemgo_history';

  String userName = 'Kaşif';
  String avatarEmoji = '🦉';
  String _dailyDate = '';
  int dailyCount = 0;
  bool dailyGeneralDone = false;
  int dailyXp = 0;
  int weeklyXp = 0;
  int totalXp = 0;
  int trophies = 0;
  int totalCorrect = 0;
  int totalAnswered = 0;
  int totalSeconds = 0;

  Map<String, int> topicCorrect = {};
  Map<String, int> topicTotal = {};
  Set<String> seenQuestionIds = {};
  List<ExamHistoryEntry> history = [];

  static const int dailyGoal = 20;

  static const List<String> _botNames = [
    'Zeynep K.', 'Mert A.', 'Efe T.', 'Defne Y.', 'Kaan D.', 'Elif S.',
    'Aras B.', 'Mira Ç.', 'Deniz Ö.', 'Ada N.', 'Yiğit K.', 'Masal E.',
    'Emir H.', 'Lina G.', 'Kerem P.', 'Eylül R.', 'Bora V.', 'Azra Z.',
    'Can M.', 'Duru L.', 'Umut C.', 'Nehir İ.', 'Alp Ş.', 'İpek U.',
    'Rüzgar T.', 'Melis A.', 'Tuna K.', 'Ceren B.', 'Toprak Y.', 'Ece D.',
    'Kuzey S.', 'Selen Ö.', 'Doruk N.', 'Asya E.',
  ];

  static const List<String> _botEmojis = [
    '🦊', '🐼', '🐨', '🐯', '🦁', '🐸', '🐧', '🐰', '🦄', '🐝', '🐢', '🐙',
  ];

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    userName = prefs.getString(_kUserName) ?? 'Kaşif';
    avatarEmoji = prefs.getString(_kAvatar) ?? '🦉';
    _dailyDate = prefs.getString(_kDailyDate) ?? _todayKey();
    dailyCount = prefs.getInt(_kDailyCount) ?? 0;
    dailyGeneralDone = prefs.getBool(_kDailyGeneralDone) ?? false;
    dailyXp = prefs.getInt(_kDailyXp) ?? 0;
    weeklyXp = prefs.getInt(_kWeeklyXp) ?? 0;
    totalXp = prefs.getInt(_kTotalXp) ?? 0;
    trophies = prefs.getInt(_kTrophies) ?? 0;
    totalCorrect = prefs.getInt(_kTotalCorrect) ?? 0;
    totalAnswered = prefs.getInt(_kTotalAnswered) ?? 0;
    totalSeconds = prefs.getInt(_kTotalSeconds) ?? 0;

    if (_dailyDate != _todayKey()) {
      _dailyDate = _todayKey();
      dailyCount = 0;
      dailyGeneralDone = false;
      dailyXp = 0;
      await prefs.setString(_kDailyDate, _dailyDate);
      await prefs.setInt(_kDailyCount, 0);
      await prefs.setBool(_kDailyGeneralDone, false);
      await prefs.setInt(_kDailyXp, 0);
    }

    topicCorrect = _decodeIntMap(prefs.getString(_kTopicCorrect));
    topicTotal = _decodeIntMap(prefs.getString(_kTopicTotal));
    seenQuestionIds = (prefs.getStringList(_kSeenIds) ?? []).toSet();

    final histRaw = prefs.getStringList(_kHistory) ?? [];
    history = histRaw
        .map((e) => ExamHistoryEntry.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Map<String, int> _decodeIntMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  bool get isDailyLocked => dailyCount >= dailyGoal;

  Duration timeUntilMidnight() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow.difference(now);
  }

  Future<void> setProfile(String name, String emoji) async {
    userName = name.trim().isEmpty ? 'Kaşif' : name.trim();
    avatarEmoji = emoji;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserName, userName);
    await prefs.setString(_kAvatar, avatarEmoji);
    notifyListeners();
  }

  Future<void> markQuestionsSeen(Iterable<String> ids) async {
    seenQuestionIds.addAll(ids);
    if (seenQuestionIds.length > 500) {
      seenQuestionIds = seenQuestionIds.skip(seenQuestionIds.length - 500).toSet();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kSeenIds, seenQuestionIds.toList());
  }

  Future<void> recordSessionResult({
    required String title,
    required List<AnswerRecord> records,
    required bool isExam,
    required bool isDailyGeneral,
  }) async {
    final correct = records.where((r) => r.isCorrect).length;
    final total = records.length;
    final elapsed = records.fold<int>(0, (sum, r) => sum + r.elapsedSeconds);
    final earnedXp = correct * 15 + (total > 0 && correct / total >= 0.7 ? 40 : 10);
    final earnedTrophies = isExam ? (correct * 3 + (correct / max(1, total) >= 0.8 ? 25 : 0)) : correct;

    totalCorrect += correct;
    totalAnswered += total;
    totalSeconds += elapsed;
    totalXp += earnedXp;
    weeklyXp += earnedXp;
    trophies += earnedTrophies;

    if (_dailyDate != _todayKey()) {
      _dailyDate = _todayKey();
      dailyCount = 0;
      dailyGeneralDone = false;
      dailyXp = 0;
    }
    dailyCount += total;
    dailyXp += earnedXp;
    if (isDailyGeneral) {
      dailyGeneralDone = true;
    }

    for (final r in records) {
      topicTotal[r.topicId] = (topicTotal[r.topicId] ?? 0) + 1;
      if (r.isCorrect) {
        topicCorrect[r.topicId] = (topicCorrect[r.topicId] ?? 0) + 1;
      }
    }

    if (isExam) {
      history.insert(
        0,
        ExamHistoryEntry(
          title: title,
          correct: correct,
          total: total,
          durationSeconds: elapsed,
          dateIso: DateTime.now().toIso8601String(),
        ),
      );
      if (history.length > 25) history = history.sublist(0, 25);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDailyDate, _dailyDate);
    await prefs.setInt(_kDailyCount, dailyCount);
    await prefs.setBool(_kDailyGeneralDone, dailyGeneralDone);
    await prefs.setInt(_kDailyXp, dailyXp);
    await prefs.setInt(_kWeeklyXp, weeklyXp);
    await prefs.setInt(_kTotalXp, totalXp);
    await prefs.setInt(_kTrophies, trophies);
    await prefs.setInt(_kTotalCorrect, totalCorrect);
    await prefs.setInt(_kTotalAnswered, totalAnswered);
    await prefs.setInt(_kTotalSeconds, totalSeconds);
    await prefs.setString(_kTopicCorrect, jsonEncode(topicCorrect));
    await prefs.setString(_kTopicTotal, jsonEncode(topicTotal));
    await prefs.setStringList(
      _kHistory,
      history.map((e) => jsonEncode(e.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in [
      _kDailyCount, _kDailyGeneralDone, _kDailyXp, _kWeeklyXp, _kTotalXp,
      _kTrophies, _kTotalCorrect, _kTotalAnswered, _kTotalSeconds,
      _kTopicCorrect, _kTopicTotal, _kSeenIds, _kHistory,
    ]) {
      await prefs.remove(k);
    }
    dailyCount = 0;
    dailyGeneralDone = false;
    dailyXp = 0;
    weeklyXp = 0;
    totalXp = 0;
    trophies = 0;
    totalCorrect = 0;
    totalAnswered = 0;
    totalSeconds = 0;
    topicCorrect = {};
    topicTotal = {};
    seenQuestionIds = {};
    history = [];
    notifyListeners();
  }

  double topicAccuracy(String topicId) {
    final t = topicTotal[topicId] ?? 0;
    if (t == 0) return 0;
    return (topicCorrect[topicId] ?? 0) / t;
  }

  double get overallAccuracy =>
      totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;

  double get avgSecondsPerQuestion =>
      totalAnswered == 0 ? 0 : totalSeconds / totalAnswered;

  List<LeaderboardEntry> buildLeaderboard({required bool weekly}) {
    final now = DateTime.now();
    final daySeed = now.year * 10000 + now.month * 100 + now.day;
    final weekSeed = (now.difference(DateTime(now.year, 1, 1)).inDays ~/ 7) + now.year * 100;
    final rand = Random(weekly ? weekSeed : daySeed);

    final entries = <LeaderboardEntry>[];
    for (int i = 0; i < _botNames.length; i++) {
      // 6-7 yaş standart ortalama: %52 - %76 doğruluk, orta seviye XP
      final acc = 0.52 + rand.nextDouble() * 0.24;
      final baseDaily = 60 + rand.nextInt(270);
      final baseWeekly = baseDaily * (2 + rand.nextInt(4)) + rand.nextInt(280);
      entries.add(
        LeaderboardEntry(
          name: _botNames[i],
          age: 6 + (i % 2),
          dailyXp: baseDaily,
          weeklyXp: baseWeekly,
          accuracy: acc,
          isUser: false,
          avatarEmoji: _botEmojis[i % _botEmojis.length],
        ),
      );
    }

    entries.add(
      LeaderboardEntry(
        name: '$userName (Sen)',
        age: 7,
        dailyXp: dailyXp,
        weeklyXp: weeklyXp,
        accuracy: totalAnswered == 0 ? 0.65 : overallAccuracy,
        isUser: true,
        avatarEmoji: avatarEmoji,
      ),
    );

    entries.sort((a, b) => weekly
        ? b.weeklyXp.compareTo(a.weeklyXp)
        : b.dailyXp.compareTo(a.dailyXp));
    return entries;
  }
}
