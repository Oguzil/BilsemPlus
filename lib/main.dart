import 'dart:async';
import 'package:flutter/material.dart';
import 'models.dart';
import 'question_bank.dart';
import 'screens.dart';
import 'theme_widgets.dart';
import 'visual_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final pm = ProgressManager();
  await pm.load();
  runApp(BilsemGoApp(pm: pm));
}

class BilsemGoApp extends StatelessWidget {
  final ProgressManager pm;
  const BilsemGoApp({super.key, required this.pm});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BilsemGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
          brightness: Brightness.dark,
        ),
      ),
      home: BilsemHomeShell(pm: pm),
    );
  }
}

class BilsemHomeShell extends StatefulWidget {
  final ProgressManager pm;
  const BilsemHomeShell({super.key, required this.pm});

  @override
  State<BilsemHomeShell> createState() => _BilsemHomeShellState();
}

class _BilsemHomeShellState extends State<BilsemHomeShell> {
  int _tabIndex = 0;

  void _startExam(String title, int count, Difficulty? diff, bool isDaily) {
    final questions = QuestionBank.generate(
      count: count,
      fixedDifficulty: diff,
      excludeIds: widget.pm.seenQuestionIds,
    );
    widget.pm.markQuestionsSeen(questions.map((q) => q.id));

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _SessionScreen(
          title: title,
          questions: questions,
          pm: widget.pm,
          isExam: true,
          isDailyGeneral: isDaily,
        ),
      ),
    );
  }

  void _startTopic(BilsemTopic topic) {
    final questions = QuestionBank.generate(
      count: 10,
      filterTopicId: topic.id,
      excludeIds: widget.pm.seenQuestionIds,
    );
    widget.pm.markQuestionsSeen(questions.map((q) => q.id));

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _SessionScreen(
          title: topic.title,
          questions: questions,
          pm: widget.pm,
          isExam: false,
          isDailyGeneral: false,
        ),
      ),
    );
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İlerlemeyi Sıfırla'),
        content: const Text('Tüm XP, kupa, geçmiş ve alan istatistikleri silinecek. Emin misin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sıfırla')),
        ],
      ),
    );
    if (ok == true) {
      await widget.pm.resetProgress();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final pm = widget.pm;
    final pages = [
      _HomeTab(
        pm: pm,
        onQuickDaily: () => _startExam('Günün Testi', 20, null, true),
        onQuickExam: () => _startExam('Karma Genel Deneme', 40, null, false),
        onOpenTab: (i) => setState(() => _tabIndex = i),
        onStartTopic: _startTopic,
      ),
      _TopicsTab(onStartTopic: _startTopic),
      ExamHubTab(pm: pm, onStartExam: _startExam),
      _LeaderboardTab(pm: pm),
      ParentReportTab(pm: pm, onReset: _confirmReset),
    ];

    return Scaffold(
      extendBody: true,
      body: BilsemSpaceBackdrop(
        child: SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: pm,
            builder: (_, __) => pages[_tabIndex],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        backgroundColor: const Color(0xFF1A0942).withValues(alpha: 0.96),
        indicatorColor: const Color(0xFF7C3AED),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.sports_esports_rounded), label: 'Oyunlar'),
          NavigationDestination(icon: Icon(Icons.assignment_rounded), label: 'Deneme'),
          NavigationDestination(icon: Icon(Icons.leaderboard_rounded), label: 'Sıralama'),
          NavigationDestination(icon: Icon(Icons.family_restroom_rounded), label: 'Veli'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final ProgressManager pm;
  final VoidCallback onQuickDaily;
  final VoidCallback onQuickExam;
  final void Function(int) onOpenTab;
  final void Function(BilsemTopic) onStartTopic;

  const _HomeTab({
    required this.pm,
    required this.onQuickDaily,
    required this.onQuickExam,
    required this.onOpenTab,
    required this.onStartTopic,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFC084FC).withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              const AppGlyphBadge(
                icon: Icons.explore_rounded,
                gradient: [Color(0xFF9333EA), Color(0xFF4F46E5)],
                size: 52,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Merhaba ${pm.userName}',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _MiniStatChip(
                          icon: Icons.auto_awesome_rounded,
                          text: '${pm.totalXp} XP',
                          color: const Color(0xFFFACC15),
                        ),
                        const SizedBox(width: 8),
                        _MiniStatChip(
                          icon: Icons.emoji_events_rounded,
                          text: '${pm.trophies} Kupa',
                          color: const Color(0xFFF472B6),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => onOpenTab(4),
                icon: const Icon(Icons.settings_rounded, color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _QuickAction(
              label: 'Günün Testi',
              icon: Icons.calendar_today_rounded,
              grad: const [Color(0xFF38BDF8), Color(0xFF0284C7)],
              onTap: onQuickDaily,
            ),
            _QuickAction(
              label: 'Genel Deneme',
              icon: Icons.rocket_launch_rounded,
              grad: const [Color(0xFFA855F7), Color(0xFF6D28D9)],
              onTap: onQuickExam,
            ),
            _QuickAction(
              label: 'Denemeler',
              icon: Icons.assignment_turned_in_rounded,
              grad: const [Color(0xFFF43F5E), Color(0xFFBE123C)],
              onTap: () => onOpenTab(2),
            ),
            _QuickAction(
              label: 'Sıralama',
              icon: Icons.emoji_events_rounded,
              grad: const [Color(0xFFFACC15), Color(0xFFEA580C)],
              onTap: () => onOpenTab(3),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _FeatureTile(
                title: 'Konu Testleri',
                subtitle: '19 soru tipi • 1000+ varyasyon',
                icon: Icons.track_changes_rounded,
                grad: const [Color(0xFF7C3AED), Color(0xFF4338CA)],
                onTap: () => onOpenTab(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _FeatureTile(
                title: 'Sınıf Sıralaması',
                subtitle: '34+ çocukla günlük yarış',
                icon: Icons.bar_chart_rounded,
                grad: const [Color(0xFFEA580C), Color(0xFFB45309)],
                onTap: () => onOpenTab(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TrophyShowcaseCard(pm: pm),
      ],
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _MiniStatChip({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> grad;
  final VoidCallback onTap;
  const _QuickAction({required this.label, required this.icon, required this.grad, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Column(
        children: [
          AppGlyphBadge(icon: icon, gradient: grad, size: 54),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> grad;
  final VoidCallback onTap;
  const _FeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.grad,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(colors: grad),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicsTab extends StatelessWidget {
  final void Function(BilsemTopic) onStartTopic;
  const _TopicsTab({required this.onStartTopic});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      itemCount: kBilsemTopics.length,
      itemBuilder: (_, i) {
        final t = kBilsemTopics[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ListTile(
            leading: AppGlyphBadge(icon: t.icon, gradient: [t.color, t.color.withValues(alpha: 0.7)], size: 44),
            title: Text(t.title, style: const TextStyle(color: Color(0xFF2E1065), fontWeight: FontWeight.w900)),
            subtitle: Text(t.subtitle, style: const TextStyle(color: Color(0xFF6D28D9), fontSize: 12)),
            trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF5B21B6)),
            onTap: () => onStartTopic(t),
          ),
        );
      },
    );
  }
}

class _LeaderboardTab extends StatefulWidget {
  final ProgressManager pm;
  const _LeaderboardTab({required this.pm});

  @override
  State<_LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends State<_LeaderboardTab> {
  bool weekly = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.pm.buildLeaderboard(weekly: weekly);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Günlük Yarış')),
              ButtonSegment(value: true, label: Text('Haftalık Yarış')),
            ],
            selected: {weekly},
            onSelectionChanged: (s) => setState(() => weekly = s.first),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            itemCount: rows.length,
            itemBuilder: (_, i) {
              final r = rows[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: r.isUser ? const Color(0xFFFDE047) : Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF5B21B6),
                    child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                  title: Text(r.name, style: const TextStyle(color: Color(0xFF1E1B4B), fontWeight: FontWeight.w900)),
                  subtitle: Text('Doğruluk: %${(r.accuracy * 100).round()}', style: const TextStyle(color: Color(0xFF4C1D95))),
                  trailing: Text(
                    '${weekly ? r.weeklyXp : r.dailyXp} XP',
                    style: const TextStyle(color: Color(0xFF2E1065), fontWeight: FontWeight.w900, fontSize: 15),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SessionScreen extends StatefulWidget {
  final String title;
  final List<BilsemQuestion> questions;
  final ProgressManager pm;
  final bool isExam;
  final bool isDailyGeneral;

  const _SessionScreen({
    required this.title,
    required this.questions,
    required this.pm,
    required this.isExam,
    required this.isDailyGeneral,
  });

  @override
  State<_SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<_SessionScreen> {
  int _idx = 0;
  int? _selected;
  bool _submitted = false;
  bool _hideMemory = false;
  int _memoryLeft = 5;
  final List<AnswerRecord> _records = [];
  DateTime _qStart = DateTime.now();
  Timer? _memoryTimer;
  Timer? _autoAdvanceTimer;

  @override
  void initState() {
    super.initState();
    _startQuestionTimers();
  }

  @override
  void dispose() {
    _memoryTimer?.cancel();
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  void _startQuestionTimers() {
    _memoryTimer?.cancel();
    _autoAdvanceTimer?.cancel();
    final q = widget.questions[_idx];
    _qStart = DateTime.now();

    if (q.isMemoryQuestion) {
      _hideMemory = false;
      _memoryLeft = 5;
      _memoryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _submitted) {
          timer.cancel();
          return;
        }
        if (_memoryLeft <= 1) {
          timer.cancel();
          setState(() {
            _memoryLeft = 0;
            _hideMemory = true;
          });
        } else {
          setState(() => _memoryLeft--);
        }
      });
    } else {
      _hideMemory = false;
      _memoryLeft = 0;
    }
  }

  void _submit(int optIdx) {
    if (_submitted) return;
    _memoryTimer?.cancel();
    final q = widget.questions[_idx];
    final elapsed = DateTime.now().difference(_qStart).inSeconds.clamp(1, 300);
    final isCorrect = optIdx == q.correctIndex;

    setState(() {
      _selected = optIdx;
      _submitted = true;
      _hideMemory = false;
      _records.add(
        AnswerRecord(
          index: _idx,
          topicId: q.topicId,
          prompt: q.prompt,
          explanation: q.explanation,
          selectedIndex: optIdx,
          correctIndex: q.correctIndex,
          elapsedSeconds: elapsed,
          question: q,
        ),
      );
    });

    final delay = isCorrect ? const Duration(milliseconds: 650) : const Duration(milliseconds: 1400);
    _autoAdvanceTimer = Timer(delay, () {
      if (mounted && _submitted) {
        _next();
      }
    });
  }

  Future<void> _next() async {
    _autoAdvanceTimer?.cancel();
    _memoryTimer?.cancel();

    if (_idx + 1 < widget.questions.length) {
      setState(() {
        _idx++;
        _selected = null;
        _submitted = false;
      });
      _startQuestionTimers();
      return;
    }

    await widget.pm.recordSessionResult(
      title: widget.title,
      records: _records,
      isExam: widget.isExam,
      isDailyGeneral: widget.isDailyGeneral,
    );

    if (!mounted) return;
    final correct = _records.where((r) => r.isCorrect).length;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Oturum Tamamlandı'),
        content: Text('${widget.title}: $correct / ${_records.length} doğru.'),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Ana Sayfaya Dön'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_idx];
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} (${_idx + 1}/${widget.questions.length})'),
        actions: [
          if (q.isMemoryQuestion && !_submitted)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: Text(
                  _hideMemory ? 'Gizli' : '${_memoryLeft}sn',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFFACC15)),
                ),
              ),
            ),
        ],
      ),
      body: BilsemSpaceBackdrop(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    q.prompt,
                    style: const TextStyle(color: Color(0xFF1E1B4B), fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  QuestionVisualCard(
                    key: ValueKey('${q.id}_$_idx'),
                    question: q,
                    hideMemoryContent: _hideMemory,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.25,
              ),
              itemCount: q.optionLabels.length,
              itemBuilder: (_, i) {
                Color bg = Colors.white;
                Color border = const Color(0xFFC4B5FD);
                if (_submitted) {
                  if (i == q.correctIndex) {
                    bg = const Color(0xFFDCFCE7);
                    border = const Color(0xFF16A34A);
                  } else if (i == _selected) {
                    bg = const Color(0xFFFEE2E2);
                    border = const Color(0xFFDC2626);
                  }
                }
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _submit(i),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border, width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            q.optionLabels[i],
                            style: const TextStyle(
                              color: Color(0xFF5B21B6),
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: OptionVisualContent(question: q, index: i),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (_submitted) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        q.explanation,
                        style: const TextStyle(color: Color(0xFF1E1B4B), fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.bolt_rounded, color: Color(0xFF7C3AED)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
