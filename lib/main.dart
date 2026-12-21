import 'dart:async';
import 'package:flutter/material.dart';
import 'avatars.dart';
import 'games_screen.dart';
import 'leaderboard_screen.dart';
import 'models.dart';
import 'parent_screen.dart';
import 'quiz_screen.dart';
import 'sound_manager.dart';
import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progress = ProgressManager();
  await progress.load();
  await SoundManager.instance.load();
  runApp(BilsemGoApp(progress: progress));
}

class BilsemGoApp extends StatelessWidget {
  final ProgressManager progress;
  const BilsemGoApp({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BilsemGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        useMaterial3: true,
      ),
      home: SplashScreen(progress: progress),
    );
  }
}

class HomeShell extends StatefulWidget {
  final ProgressManager progress;
  const HomeShell({super.key, required this.progress});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.progress.isDailyLocked) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  String _fmtLock(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildHomeTab(context),
      BilsemGamesScreen(progress: widget.progress),
      _buildModesTab(context),
      LeaderboardScreen(progress: widget.progress),
      ParentScreen(progress: widget.progress),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      body: SafeArea(child: screens[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          SoundManager.instance.playTap();
          setState(() => _tab = i);
        },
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

  Widget _buildHomeTab(BuildContext context) {
    final p = widget.progress;
    final locked = p.isDailyLocked;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OnboardingScreen(progress: p))),
              child: StyledAvatar(index: p.avatarIndex, size: 54),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Merhaba ${p.userName}! 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                  Text('⭐ ${p.totalXp} XP • 🏆 ${p.trophies} Kupa', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF6D28D9))),
                ],
              ),
            ),
            AnimatedBuilder(
              animation: SoundManager.instance,
              builder: (_, __) => IconButton(
                icon: Icon(
                  SoundManager.instance.isMuted
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  color: const Color(0xFF6D28D9),
                ),
                onPressed: () {
                  SoundManager.instance.toggleMute();
                  SoundManager.instance.playTap();
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings_rounded, color: Color(0xFF64748B)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OnboardingScreen(progress: p))),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text('⚡ Hemen Başla', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuickCircle(
              label: locked ? _fmtLock(p.timeUntilMidnight()) : 'Günün Testi',
              icon: locked ? Icons.lock_clock_rounded : Icons.calendar_today_rounded,
              color: const Color(0xFF0EA5E9),
              onTap: locked
                  ? null
                  : () {
                      SoundManager.instance.playTap();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(title: 'Günün Testi', progress: p, questionCount: 12),
                        ),
                      );
                    },
            ),
            _QuickCircle(
              label: 'Genel\nDeneme',
              icon: Icons.rocket_launch_rounded,
              color: const Color(0xFF8B5CF6),
              onTap: p.dailyGeneralDone
                  ? null
                  : () {
                      SoundManager.instance.playTap();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(
                            title: 'Günlük Genel Deneme',
                            progress: p,
                            questionCount: 20,
                            isExam: true,
                            examDurationSeconds: 15 * 60,
                            isDailyGeneral: true,
                          ),
                        ),
                      );
                    },
            ),
            _QuickCircle(
              label: 'Yanlışlarım',
              icon: Icons.lightbulb_rounded,
              color: const Color(0xFFF43F5E),
              onTap: () {
                SoundManager.instance.playTap();
                if (p.lastMistakes.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Henüz inceleyecek yanlış sorun yok!')),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuestionAnalysisScreen(
                        title: 'Son Yanlışlarım',
                        records: p.lastMistakes,
                        initialOnlyWrong: true,
                      ),
                    ),
                  );
                }
              },
            ),
            _QuickCircle(
              label: 'Sıralama',
              icon: Icons.emoji_events_rounded,
              color: const Color(0xFFF59E0B),
              onTap: () {
                SoundManager.instance.playTap();
                setState(() => _tab = 3);
              },
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionHeader(number: '1', title: 'Pratik Yap', subtitle: 'Konu seç ve kolaydan zora çöz'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BigRoadCard(
                title: 'Konu Testleri',
                subtitle: '16 farklı soru tipi',
                icon: Icons.track_changes_rounded,
                bg: const Color(0xFFE0F2FE),
                accent: const Color(0xFF0284C7),
                onTap: () {
                  SoundManager.instance.playTap();
                  _openTopicPicker(context);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BigRoadCard(
                title: 'Sınıf Sıralaması',
                subtitle: '34+ çocukla günlük yarış',
                icon: Icons.leaderboard_rounded,
                bg: const Color(0xFFFEF3C7),
                accent: const Color(0xFFD97706),
                onTap: () {
                  SoundManager.instance.playTap();
                  setState(() => _tab = 3);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _SectionHeader(number: '2', title: 'Oyna & Pekiştir', subtitle: 'Becerileri oyunla güçlendir'),
        const SizedBox(height: 10),
        _BigRoadCard(
          title: 'BİLSEM Oyun Dünyaları',
          subtitle: '9 dünya • gölge, matris, hafıza, kağıt katlama ve daha fazlası',
          icon: Icons.psychology_rounded,
          bg: const Color(0xFFDCFCE7),
          accent: const Color(0xFF16A34A),
          onTap: () {
            SoundManager.instance.playTap();
            setState(() => _tab = 1);
          },
        ),
        const SizedBox(height: 18),
        _SectionHeader(number: '3', title: 'Kendini Dene', subtitle: '40 soruluk tam denemeler'),
        const SizedBox(height: 10),
        _BigRoadCard(
          title: 'Kolay • Orta • Zor Denemeler',
          subtitle: '40 soruluk sınavlar ve soru sonu yanlış değerlendirmesi',
          icon: Icons.assignment_turned_in_rounded,
          bg: const Color(0xFFFCE7F3),
          accent: const Color(0xFFDB2777),
          onTap: () {
            SoundManager.instance.playTap();
            setState(() => _tab = 2);
          },
        ),
      ],
    );
  }

  void _openTopicPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        children: kBilsemTopics
            .map(
              (t) => ListTile(
                leading: CircleAvatar(backgroundColor: t.color.withValues(alpha: 0.15), child: Icon(t.icon, color: t.color)),
                title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(t.subtitle),
                onTap: () {
                  SoundManager.instance.playTap();
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(title: t.title, progress: widget.progress, questionCount: 10, filterTopicId: t.id),
                    ),
                  );
                },
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildModesTab(BuildContext context) {
    final p = widget.progress;
    final exams = [
      ('Kolay Deneme Sınavı (40 Soru)', 40, 30 * 60, Difficulty.easy, const Color(0xFFDCFCE7), const Color(0xFF15803D)),
      ('Orta Deneme Sınavı (40 Soru)', 40, 30 * 60, Difficulty.medium, const Color(0xFFFEF3C7), const Color(0xFFB45309)),
      ('Zor Deneme Sınavı (40 Soru)', 40, 30 * 60, Difficulty.hard, const Color(0xFFFEE2E2), const Color(0xFFB91C1C)),
      ('Karma Genel Deneme (20 Soru)', 20, 15 * 60, null, const Color(0xFFEDE9FE), const Color(0xFF6D28D9)),
      ('Hız Maratonu (16 Soru • Tüm Tipler)', 16, 10 * 60, null, const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        const Text('Deneme Sınavları', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF3B0764))),
        const SizedBox(height: 4),
        const Text('Her sınavda tüm soru tiplerinden dengeli soru gelir; bitişte yanlışlarını görselli inceleyebilirsin.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        const SizedBox(height: 14),
        ...exams.map(
          (m) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              tileColor: m.$5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(m.$1, style: TextStyle(fontWeight: FontWeight.w900, color: m.$6)),
              subtitle: Text('Süre: ${m.$3 ~/ 60} dk • ${m.$4 == null ? "Kolaydan zora" : "Sabit seviye"}'),
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: m.$6),
              onTap: () {
                SoundManager.instance.playTap();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(
                      title: m.$1,
                      progress: p,
                      questionCount: m.$2,
                      fixedDifficulty: m.$4,
                      isExam: true,
                      examDurationSeconds: m.$3,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickCircle extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _QuickCircle({required this.label, required this.icon, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onTap == null ? Colors.grey.shade400 : color,
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E1B4B))),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  const _SectionHeader({required this.number, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: const Color(0xFF6D28D9),
          child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
        ),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        const SizedBox(width: 8),
        Expanded(child: Text('• $subtitle', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600))),
      ],
    );
  }
}

class _BigRoadCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  const _BigRoadCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.16), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
